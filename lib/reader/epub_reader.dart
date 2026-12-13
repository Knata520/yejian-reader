import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../core/preferences.dart';
import '../core/theme.dart';
import '../services/local_asset_server.dart';
import 'reader_engine.dart';

class EpubReader extends StatefulWidget {
  const EpubReader({
    super.key,
    required this.file,
    required this.initial,
    required this.fonts,
    required this.preferences,
    required this.commands,
    required this.onLocation,
    required this.onContents,
    required this.onSelection,
    required this.onActivity,
    required this.onTranslate,
  });
  final File file;
  final String initial;
  final Directory fonts;
  final Preferences preferences;
  final ReaderCommands commands;
  final ValueChanged<ReaderLocation> onLocation;
  final ValueChanged<List<ContentsEntry>> onContents;
  final ValueChanged<ReaderSelection?> onSelection;
  final VoidCallback onActivity;
  final VoidCallback onTranslate;

  @override
  State<EpubReader> createState() => _EpubReaderState();
}

class _EpubReaderState extends State<EpubReader> {
  late final Future<(EpubAssetServer, WebViewEnvironment?)> _startup;
  InAppWebViewController? _controller;
  bool _ready = false;
  String? _error;

  static Future<WebViewEnvironment>? _windowsEnvironment;

  @override
  void initState() {
    super.initState();
    _startup = _start();
    widget.preferences.addListener(_settingsChanged);
    widget.commands.turn = (direction) => _evaluate('turn($direction)');
    widget.commands.jump = (locator) =>
        _evaluate('jump(${jsonEncode(locator)})');
    widget.commands.clearSelection = () =>
        unawaited(_evaluate('clearSelection()'));
  }

  Future<(EpubAssetServer, WebViewEnvironment?)> _start() async {
    final environment = Platform.isWindows
        ? await _getWindowsEnvironment()
        : null;
    final server = await EpubAssetServer.start(widget.file, widget.fonts);
    if (!mounted) await server.close();
    return (server, environment);
  }

  Future<WebViewEnvironment> _getWindowsEnvironment() async {
    final pending = _windowsEnvironment ??= WebViewEnvironment.create(
      settings: WebViewEnvironmentSettings(
        userDataFolder: Directory('${widget.fonts.parent.path}/webview2').path,
      ),
    );
    try {
      return await pending;
    } catch (_) {
      if (identical(_windowsEnvironment, pending)) _windowsEnvironment = null;
      rethrow;
    }
  }

  @override
  void dispose() {
    widget.preferences.removeListener(_settingsChanged);
    widget.commands.turn = null;
    widget.commands.jump = null;
    widget.commands.clearSelection = null;
    unawaited(
      _startup.then<void>((data) => data.$1.close(), onError: (Object _) {}),
    );
    super.dispose();
  }

  String _color(Color color) =>
      '#${color.toARGB32().toRadixString(16).substring(2)}';

  String _configuration() {
    final prefs = widget.preferences;
    final (background, foreground) = readingColors(prefs.palette);
    return jsonEncode({
      'background': _color(background),
      'foreground': _color(foreground),
      'dark': prefs.palette == ReaderPalette.ink,
      'motion': prefs.motion.name,
      'dual': Platform.isWindows && prefs.dualPage,
      'size': prefs.fontSize,
      'line': prefs.lineHeight,
      'gap': prefs.paragraphGap,
      'margin': prefs.margin,
      'font': prefs.font,
      'customFont': prefs.customFonts.contains(prefs.font),
      'volume': prefs.flag('volumeKeys'),
    });
  }

  void _settingsChanged() {
    if (_ready) unawaited(_evaluate('useSettings(${_configuration()})'));
  }

  Future<void> _evaluate(String statement) async {
    final controller = _controller;
    if (controller == null || !mounted) return;
    await controller.evaluateJavascript(
      source: 'window.readerBridge?.$statement',
    );
  }

  void _connect(InAppWebViewController controller) {
    _controller = controller;
    controller.addJavaScriptHandler(
      handlerName: 'bridgeReady',
      callback: (args) {
        if (!_ready) {
          _ready = true;
          unawaited(
            _evaluate(
              'open(${jsonEncode(widget.initial)}, ${_configuration()})',
            ),
          );
        }
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'location',
      callback: (args) {
        if (!mounted || args.isEmpty || args.first is! Map) return;
        final location = args.first as Map;
        if (location['locator'] is String && location['percent'] is num) {
          widget.onLocation(
            ReaderLocation(
              location['locator'] as String,
              (location['percent'] as num).toDouble(),
            ),
          );
        }
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'contents',
      callback: (args) {
        if (!mounted || args.isEmpty || args.first is! List) return;
        widget.onContents([
          for (final item in args.first as List)
            ContentsEntry(
              item['label']?.toString() ?? '未命名章节',
              item['locator'].toString(),
              (item['depth'] as num).toInt(),
            ),
        ]);
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'selection',
      callback: (args) {
        if (!mounted) return;
        final data = args.firstOrNull;
        widget.onSelection(
          data is Map
              ? ReaderSelection(
                  data['text'].toString(),
                  data['context'].toString(),
                  data['locator'].toString(),
                )
              : null,
        );
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'interaction',
      callback: (_) {
        if (mounted) widget.onActivity();
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'tapCenter',
      callback: (_) {
        if (mounted) widget.commands.onTapCenter?.call();
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'translate',
      callback: (_) {
        if (mounted) widget.onTranslate();
      },
    );
    controller.addJavaScriptHandler(
      handlerName: 'readerError',
      callback: (args) {
        if (mounted) setState(() => _error = args.firstOrNull?.toString());
      },
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _startup,
    builder: (context, snapshot) {
      final error = snapshot.error ?? _error;
      if (error != null) {
        return Center(
          child: Text('无法打开 EPUB\n$error', textAlign: TextAlign.center),
        );
      }
      final startup = snapshot.data;
      if (startup == null) {
        return const Center(child: CircularProgressIndicator());
      }
      final start = startup.$1.url;
      return InAppWebView(
        webViewEnvironment: startup.$2,
        initialUrlRequest: URLRequest(url: WebUri(start.toString())),
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled: true,
          useShouldOverrideUrlLoading: true,
          allowFileAccess: false,
          allowContentAccess: false,
          disableContextMenu: true,
        ),
        shouldOverrideUrlLoading: (controller, action) async {
          final url = action.request.url;
          if (!action.isForMainFrame || url?.toString() == start.toString()) {
            return NavigationActionPolicy.ALLOW;
          }
          return NavigationActionPolicy.CANCEL;
        },
        onWebViewCreated: _connect,
        onReceivedError: (controller, request, error) {
          if (mounted && request.isForMainFrame == true) {
            setState(() => _error = error.description);
          }
        },
      );
    },
  );
}
