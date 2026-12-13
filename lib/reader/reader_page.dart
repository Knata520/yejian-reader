import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:synchronized/synchronized.dart';
import 'package:window_manager/window_manager.dart';

import '../app.dart';
import '../core/preferences.dart';
import '../core/theme.dart';
import '../data/database.dart';
import '../services/translation.dart';
import '../ui/settings.dart';
import 'epub_reader.dart';
import 'pdf_reader.dart';
import 'reader_engine.dart';
import 'txt_reader.dart';

class ReaderEntry extends ConsumerStatefulWidget {
  const ReaderEntry({super.key, required this.hash});
  final String hash;
  @override
  ConsumerState<ReaderEntry> createState() => _ReaderEntryState();
}

class _ReaderEntryState extends ConsumerState<ReaderEntry> {
  late final _app = ref.read(servicesProvider);
  late final _book = _load();

  Future<(Book, File, ReadingProgress?)?> _load() async {
    final book = await _app.store.book(widget.hash);
    if (book == null || book.deleted || !book.hasLocalFile) return null;
    final file = _app.storage.bookFile(book.fileHash, book.format);
    if (!await file.exists()) return null;
    await _app.store.opened(book.fileHash);
    return (book, file, await _app.store.progress(book.fileHash));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _book,
    builder: (context, snapshot) {
      final item = snapshot.data;
      if (item != null) {
        return ReadingPage(
          app: _app,
          book: item.$1,
          file: item.$2,
          progress: item.$3,
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('阅读')),
        body: Center(
          child: snapshot.hasError
              ? Text('无法打开书籍\n${snapshot.error}')
              : snapshot.connectionState == ConnectionState.done
              ? const Text('本机缺少此书，请从书库拉取或重新导入')
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}

class ReadingPage extends StatefulWidget {
  const ReadingPage({
    super.key,
    required this.app,
    required this.book,
    required this.file,
    required this.progress,
  });
  final AppServices app;
  final Book book;
  final File file;
  final ReadingProgress? progress;

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage>
    with WidgetsBindingObserver, WindowListener {
  static const _volume = MethodChannel('offlinereader/reader');
  static const _toolbarHeight = 40.0;
  static const _selectionActionsHeight = 32.0;
  late final _commands = ReaderCommands(onTapCenter: _toggleTopBar);
  final _writes = Lock();
  final _focus = FocusNode(debugLabel: '阅读快捷键');
  final _scaffold = GlobalKey<ScaffoldState>();
  final _clock = Stopwatch()..start();
  DateTime? _sessionStart;
  int _seconds = 0;
  int _activeTime = 0;
  DateTime _lastActivity = DateTime.now();
  int _minuteOfDay = _localMinute();
  bool _foreground = true;
  bool _leaving = false;
  bool _canPop = false;
  bool _dirty = false;
  bool _layout = false;
  bool _autoFinish = false;
  bool _restoring = false;
  late bool _showTopBar = !_androidLayout;
  EdgeInsets? _cutout;
  Timer? _timer;
  Timer? _saving;
  Timer? _autoTranslate;
  StreamSubscription<String>? _translationSub;
  late final String _initial = widget.progress?.locator ?? '';
  late ReaderLocation _location = ReaderLocation(
    _initial,
    widget.progress?.percent ?? 0,
  );
  late final _marks = widget.app.store.watchBookmarks(widget.book.fileHash);
  List<ContentsEntry> _outline = [];
  ReaderSelection? _selection;
  String? _translation;
  bool _translating = false;
  TranslationMode _lastMode = TranslationMode.literal;

  bool get _androidLayout => defaultTargetPlatform == TargetPlatform.android;

  static int _localMinute() {
    final now = DateTime.now();
    return now.hour * 60 + now.minute;
  }

  void _updateTime() {
    final minute = _localMinute();
    if (minute != _minuteOfDay) setState(() => _minuteOfDay = minute);
  }

  Future<void> _readingSystemUi(bool reading) async {
    if (!Platform.isAndroid) return;
    await SystemChrome.setEnabledSystemUIMode(
      reading ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
    if (reading && (!mounted || _leaving || !_foreground)) return;
    await _volume.invokeMethod<void>('readingSystemUi', reading);
    if (reading) await _updateCutout();
  }

  Future<void> _updateCutout() async {
    final insets = await _volume.invokeListMethod<double>('displayCutout');
    if (!mounted || _leaving || insets == null) return;
    final cutout = EdgeInsets.fromLTRB(
      insets[0],
      insets[1],
      insets[2],
      insets[3],
    );
    if (cutout != _cutout) setState(() => _cutout = cutout);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (Platform.isWindows) windowManager.addListener(this);
    widget.app.flushReader = _flush;
    widget.app.preferences.addListener(_preferenceChanged);
    unawaited(_readingSystemUi(true));
    if (Platform.isAndroid) {
      _volume.setMethodCallHandler((call) async {
        if (call.method == 'turn' && call.arguments is int && mounted) {
          _turn(call.arguments as int);
        }
      });
      _preferenceChanged();
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateTime();
      _tick();
      if (_seconds >= 30) unawaited(_saveSession());
    });
  }

  void _preferenceChanged() {
    if (Platform.isAndroid) {
      unawaited(
        _volume.invokeMethod<void>(
          'enabled',
          _foreground && !_layout && widget.app.preferences.flag('volumeKeys'),
        ),
      );
    }
  }

  void _tick() {
    final elapsed = _clock.elapsed.inMilliseconds;
    final delta = elapsed - _activeTime;
    _activeTime = elapsed;
    if (!_foreground || delta > 2500) return;
    if (DateTime.now().difference(_lastActivity).inSeconds >= 120) {
      if (_seconds > 0) unawaited(_saveSession());
      return;
    }
    _sessionStart ??= DateTime.now().subtract(Duration(milliseconds: delta));
    if (delta >= 750) _seconds++;
  }

  void _activity() {
    _lastActivity = DateTime.now();
  }

  Future<void> _saveSession() async {
    final start = _sessionStart;
    final seconds = _seconds;
    if (start == null || seconds == 0) return;
    _sessionStart = null;
    _seconds = 0;
    try {
      await widget.app.store.addSession(widget.book.fileHash, start, seconds);
    } on Object {
      _sessionStart = start;
      _seconds += seconds;
    }
  }

  void _visibility(bool active) {
    if (active && !_leaving) {
      unawaited(_readingSystemUi(true));
      _updateTime();
    }
    if (_foreground == active) return;
    _foreground = active;
    _preferenceChanged();
    if (active) {
      _activity();
      _activeTime = _clock.elapsed.inMilliseconds;
    } else {
      unawaited(_flush());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _visibility(state == AppLifecycleState.resumed);
  @override
  void didChangeMetrics() {
    if (Platform.isAndroid && !_leaving) unawaited(_updateCutout());
  }

  @override
  void onWindowBlur() => _visibility(false);
  @override
  void onWindowFocus() => _visibility(true);
  @override
  void onWindowMinimize() => _visibility(false);
  @override
  void onWindowRestore() => _visibility(true);

  void _updateLocation(ReaderLocation next) {
    if (!mounted || _leaving || next.locator.isEmpty) return;
    // Native viewers report an initial layout before restoring a saved position.
    if (!_restoring &&
        _initial.isNotEmpty &&
        next.locator != _initial &&
        next.percent < .01 &&
        _location.percent > .01) {
      return;
    }
    final hadLocation = _restoring;
    _restoring = true;
    if (next.locator == _location.locator &&
        (next.percent - _location.percent).abs() < .000001) {
      return;
    }
    setState(() {
      _location = next;
      if (hadLocation && _androidLayout) _showTopBar = false;
    });
    _dirty = true;
    _saving?.cancel();
    _saving = Timer(
      const Duration(seconds: 1),
      () => unawaited(_saveProgress()),
    );
  }

  Future<void> _saveProgress() => _writes.synchronized(() async {
    if (!_dirty || _location.locator.isEmpty) return;
    final snapshot = _location;
    _dirty = false;
    try {
      final completed = await widget.app.store.saveProgress(
        widget.book.fileHash,
        snapshot.locator,
        snapshot.percent,
      );
      if (mounted && completed && !_leaving) setState(() => _autoFinish = true);
    } on Object {
      _dirty = true;
      if (mounted && !_leaving) _notice('进度保存失败');
    }
  });

  Future<void> _flush() async {
    _saving?.cancel();
    await Future.wait([_saveProgress(), _saveSession()]);
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    unawaited(_readingSystemUi(false));
    await _flush();
    if (mounted) {
      setState(() => _canPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pop();
      });
    }
  }

  @override
  void dispose() {
    unawaited(_readingSystemUi(false));
    _timer?.cancel();
    _saving?.cancel();
    _autoTranslate?.cancel();
    unawaited(_translationSub?.cancel());
    widget.app.flushReader = null;
    widget.app.preferences.removeListener(_preferenceChanged);
    WidgetsBinding.instance.removeObserver(this);
    if (Platform.isWindows) windowManager.removeListener(this);
    if (Platform.isAndroid) {
      _volume.setMethodCallHandler(null);
      unawaited(_volume.invokeMethod<void>('enabled', false));
    }
    if (!_leaving) unawaited(_flush());
    _focus.dispose();
    super.dispose();
  }

  void _notice(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _toggleTopBar() {
    if (!_androidLayout || _leaving || _selection != null) return;
    setState(() => _showTopBar = !_showTopBar);
  }

  void _hideTopBar() {
    if (_androidLayout && _showTopBar) setState(() => _showTopBar = false);
  }

  void _turn(int direction) {
    _activity();
    _hideTopBar();
    _clearSelection();
    _commands.turn?.call(direction);
  }

  void _jump(String locator) {
    _activity();
    _hideTopBar();
    _clearSelection();
    _commands.jump?.call(locator);
  }

  void _clearSelection() {
    _commands.clearSelection?.call();
    _setSelection(null);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        _layout ||
        _scaffold.currentState?.isEndDrawerOpen == true) {
      return KeyEventResult.ignored;
    }
    if (HardwareKeyboard.instance.isControlPressed &&
        event.logicalKey == LogicalKeyboardKey.keyT) {
      if (_selection != null) _translate(TranslationMode.literal);
      return KeyEventResult.handled;
    }
    final backward = [LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.pageUp];
    final forward = [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.pageDown,
      LogicalKeyboardKey.space,
    ];
    if (backward.contains(event.logicalKey) ||
        forward.contains(event.logicalKey)) {
      _turn(backward.contains(event.logicalKey) ? -1 : 1);
      return KeyEventResult.handled;
    }
    _activity();
    return KeyEventResult.ignored;
  }

  void _setSelection(ReaderSelection? selected) {
    if (!mounted ||
        (selected == null && _selection == null) ||
        (selected?.text == _selection?.text &&
            selected?.locator == _selection?.locator)) {
      return;
    }
    _activity();
    _autoTranslate?.cancel();
    unawaited(_translationSub?.cancel());
    setState(() {
      _selection = selected;
      if (selected != null && _androidLayout) _showTopBar = false;
      _translation = null;
      _translating = false;
      _lastMode = TranslationMode.literal;
    });
    if (selected != null && widget.app.preferences.flag('autoTranslate')) {
      _autoTranslate = Timer(
        const Duration(milliseconds: 450),
        () => _translate(TranslationMode.literal),
      );
    }
  }

  void _translate(TranslationMode mode, {bool forceRefresh = false}) {
    final selected = _selection;
    if (selected == null || _translating) return;
    _autoTranslate?.cancel();
    unawaited(_translationSub?.cancel());
    setState(() {
      _lastMode = mode;
      _translating = true;
      _translation = null;
    });
    final text = selected.text.length > 4500
        ? selected.text.substring(0, 4500)
        : selected.text;
    _translationSub = widget.app.translations
        .translate(text, mode: mode, forceRefresh: forceRefresh)
        .listen(
          (value) {
            if (mounted && identical(_selection, selected)) {
              setState(() => _translation = value);
            }
          },
          onError: (Object error) {
            if (mounted && identical(_selection, selected)) {
              setState(() {
                _translation = TranslationService.message(error);
                _translating = false;
              });
            }
          },
          onDone: () {
            if (mounted && identical(_selection, selected)) {
              setState(() => _translating = false);
            }
          },
        );
  }

  Future<void> _excerpt() async {
    final selected = _selection;
    if (selected == null) return;
    var note = '';
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('保存摘录'),
        content: SizedBox(
          width: 430,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  selected.text,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                TextField(
                  maxLines: 3,
                  onChanged: (value) => note = value,
                  decoration: const InputDecoration(labelText: '备注（可选）'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (save != true) return;
    await widget.app.store.saveBookmark(
      widget.book.fileHash,
      selected.locator,
      excerpt: selected.text,
      note: note.trim(),
    );
    if (mounted) {
      _clearSelection();
      _notice('摘录已保存');
    }
  }

  void _contents(List<ContentsEntry> value) {
    if (mounted) setState(() => _outline = value);
  }

  Future<void> _settings() async {
    if (_layout) return;
    setState(() => _layout = true);
    _preferenceChanged();
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 540),
      builder: (context) => FractionallySizedBox(
        heightFactor: .77,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          child: ReadingOptions(
            app: widget.app,
            isPdf: widget.book.format == 'pdf',
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _layout = false);
    _preferenceChanged();
    _focus.requestFocus();
  }

  Widget _engine(Preferences prefs) => switch (widget.book.format) {
    'txt' => TxtReader(
      path: widget.file.path,
      initial: _initial,
      preferences: prefs,
      commands: _commands,
      onLocation: _updateLocation,
      onContents: _contents,
      onSelection: _setSelection,
    ),
    'epub' => EpubReader(
      file: widget.file,
      initial: _initial,
      fonts: widget.app.fonts,
      preferences: prefs,
      commands: _commands,
      onLocation: _updateLocation,
      onContents: _contents,
      onSelection: _setSelection,
      onActivity: _activity,
      onTranslate: () => _translate(TranslationMode.literal),
    ),
    _ => PdfReader(
      path: widget.file.path,
      initial: _initial,
      preferences: prefs,
      commands: _commands,
      onLocation: _updateLocation,
      onContents: _contents,
      onSelection: _setSelection,
      onActivity: _activity,
    ),
  };

  Widget _sidebar(List<Bookmark> marks) => Drawer(
    child: SafeArea(
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: '目录'),
                Tab(text: '书签与摘录'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _outline.isEmpty
                      ? const Center(child: Text('本书没有目录'))
                      : ListView.builder(
                          itemCount: _outline.length,
                          itemBuilder: (context, index) {
                            final entry = _outline[index];
                            return ListTile(
                              contentPadding: EdgeInsets.only(
                                left: 14 + entry.depth.clamp(0, 5) * 12.0,
                                right: 12,
                              ),
                              title: Text(entry.label),
                              onTap: () {
                                Navigator.pop(context);
                                _jump(entry.locator);
                              },
                            );
                          },
                        ),
                  marks.isEmpty
                      ? const Center(child: Text('还没有书签或摘录'))
                      : ListView.builder(
                          itemCount: marks.length,
                          itemBuilder: (context, index) {
                            final mark = marks[index];
                            return ListTile(
                              leading: Icon(
                                mark.excerpt.isEmpty
                                    ? Icons.bookmark_border
                                    : Icons.format_quote,
                              ),
                              title: Text(
                                mark.excerpt.isEmpty
                                    ? mark.locator
                                    : mark.excerpt,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: mark.note.isEmpty
                                  ? null
                                  : Text(
                                      mark.note,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                              trailing: IconButton(
                                tooltip: '移除书签',
                                onPressed: () =>
                                    widget.app.store.deleteBookmark(mark.uuid),
                                icon: const Icon(Icons.delete_outline),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                _jump(mark.locator);
                              },
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  double _selectionResultHeight(TranslationMode mode) {
    final height = MediaQuery.sizeOf(context).height;
    return mode == TranslationMode.analysis
        ? height * .45
        : math.min(220, height * .30);
  }

  String get _selectionResult {
    final result = _translation ?? '';
    if (_lastMode != TranslationMode.analysis) return result;
    var analysis = result;
    if (result.trimLeft().startsWith('【原文】')) {
      final translationStart = result.indexOf('【译文】');
      analysis = translationStart < 0 ? '' : result.substring(translationStart);
    }
    final original = '【原文】\n${_selection!.text}';
    return analysis.isEmpty ? original : '$original\n\n$analysis';
  }

  Widget _selectionAction(String label, VoidCallback? onPressed) => Expanded(
    child: TextButton(
      style: TextButton.styleFrom(
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      onPressed: onPressed,
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
    ),
  );

  Widget _selectionCard() => Material(
    elevation: 6,
    borderRadius: BorderRadius.circular(13),
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(8, 3, 8, 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: _selectionActionsHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _selectionAction(
                  '翻译',
                  _translating
                      ? null
                      : () => _translate(TranslationMode.literal),
                ),
                _selectionAction(
                  '词法解析',
                  _translating
                      ? null
                      : () => _translate(TranslationMode.analysis),
                ),
                _selectionAction(
                  '复制',
                  () =>
                      Clipboard.setData(ClipboardData(text: _selection!.text)),
                ),
                _selectionAction('摘录', _excerpt),
                SizedBox(
                  width: _selectionActionsHeight,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: '关闭划词卡片',
                    onPressed: _clearSelection,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ),
              ],
            ),
          ),
          if (_translating) const LinearProgressIndicator(),
          if (_translation != null || _lastMode == TranslationMode.analysis)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: _selectionResultHeight(_lastMode),
              ),
              child: Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(9, 9, 38, 9),
                      child: SelectableText(_selectionResult),
                    ),
                  ),
                  if (_translation != null && !_translating)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: SizedBox.square(
                        dimension: _selectionActionsHeight,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.refresh, size: 17),
                          tooltip: '重译',
                          onPressed: () =>
                              _translate(_lastMode, forceRefresh: true),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Widget _topBar(bool marked, EdgeInsets insets) {
    final background =
        Theme.of(context).appBarTheme.backgroundColor ??
        Theme.of(context).colorScheme.surface;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: !_showTopBar,
        child: ExcludeSemantics(
          excluding: !_showTopBar,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            offset: _showTopBar ? Offset.zero : const Offset(0, -1),
            child: Material(
              color: background,
              elevation: 2,
              child: Padding(
                padding: insets.copyWith(bottom: 0),
                child: AppBar(
                  primary: false,
                  backgroundColor: background,
                  toolbarHeight: _toolbarHeight,
                  titleSpacing: 4,
                  leading: IconButton(
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    tooltip: '返回书库',
                    onPressed: _leave,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  title: Text(
                    widget.book.title,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  actions: [
                    IconButton(
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                      tooltip: '目录与摘录',
                      onPressed: () => _scaffold.currentState?.openEndDrawer(),
                      icon: const Icon(Icons.format_list_bulleted),
                    ),
                    IconButton(
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                      tooltip: marked ? '移除页书签' : '添加页书签',
                      onPressed: _location.locator.isEmpty
                          ? null
                          : () => widget.app.store.saveBookmark(
                              widget.book.fileHash,
                              _location.locator,
                            ),
                      icon: Icon(
                        marked ? Icons.bookmark : Icons.bookmark_border,
                      ),
                    ),
                    IconButton(
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                      tooltip: '阅读设置',
                      onPressed: _settings,
                      icon: const Icon(Icons.tune),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _canPop,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) unawaited(_leave());
    },
    child: ListenableBuilder(
      listenable: widget.app.preferences,
      builder: (context, _) => StreamBuilder(
        stream: _marks,
        builder: (context, snapshot) {
          final marks = snapshot.data ?? [];
          final marked = marks.any(
            (row) => row.locator == _location.locator && row.excerpt.isEmpty,
          );
          final safe = MediaQuery.viewPaddingOf(context);
          final insets = (_androidLayout ? _cutout ?? safe : safe).copyWith(
            bottom: 0,
          );
          final readerInsets = _androidLayout
              ? insets
              : insets.copyWith(top: insets.top + _toolbarHeight);
          return Scaffold(
            key: _scaffold,
            endDrawer: _sidebar(marks),
            backgroundColor: readingColors(widget.app.preferences.palette).$1,
            body: Focus(
              autofocus: true,
              focusNode: _focus,
              onKeyEvent: _key,
              child: Listener(
                onPointerDown: (_) => _activity(),
                onPointerSignal: (_) => _activity(),
                onPointerMove: (_) => _activity(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: readerInsets,
                      child: _engine(widget.app.preferences),
                    ),
                    if (_selection != null)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                          // Anchor the actions above the result area so streaming
                          // and retranslation cannot move the buttons.
                          child: SizedBox(
                            height:
                                _selectionResultHeight(
                                  TranslationMode.analysis,
                                ) +
                                _selectionActionsHeight +
                                12,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 520,
                                ),
                                child: _selectionCard(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_autoFinish && _selection == null)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            elevation: 4,
                            borderRadius: BorderRadius.circular(10),
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 14),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('已标记为读完'),
                                  TextButton(
                                    onPressed: () async {
                                      await widget.app.store.setFinished(
                                        widget.book.fileHash,
                                        false,
                                      );
                                      if (mounted) {
                                        setState(() => _autoFinish = false);
                                      }
                                    },
                                    child: const Text('撤销'),
                                  ),
                                  IconButton(
                                    tooltip: '关闭',
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () =>
                                        setState(() => _autoFinish = false),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    _topBar(marked, insets),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: SizedBox(
                height: 36,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          '${(_minuteOfDay ~/ 60).toString().padLeft(2, '0')}:'
                          '${(_minuteOfDay % 60).toString().padLeft(2, '0')}',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                    IconButton(
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                      tooltip: '上一页',
                      onPressed: () => _turn(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    SizedBox(
                      width: 92,
                      child: Text(
                        '${(_location.percent * 100).toStringAsFixed(1)}%',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    IconButton(
                      iconSize: 20,
                      visualDensity: VisualDensity.compact,
                      tooltip: '下一页',
                      onPressed: () => _turn(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
