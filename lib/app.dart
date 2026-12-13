import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:window_manager/window_manager.dart';

import 'core/preferences.dart';
import 'core/theme.dart';
import 'data/database.dart';
import 'data/reader_store.dart';
import 'reader/reader_page.dart';
import 'services/covers.dart';
import 'services/import_books.dart';
import 'services/lan_sync.dart';
import 'services/library_storage.dart';
import 'services/sync_store.dart';
import 'services/translation.dart';
import 'ui/home.dart';

final servicesProvider = Provider<AppServices>(
  (ref) => throw StateError('应用服务尚未初始化'),
);

class AppServices {
  AppServices(this.db, this.preferences, Directory root)
    : store = ReaderStore(db, preferences.deviceId),
      fonts = Directory(p.join(root.path, 'fonts')),
      defaultLibrary = Directory(p.join(root.path, 'library'));

  final ReaderDatabase db;
  final Preferences preferences;
  final ReaderStore store;
  final Directory fonts;
  final Directory defaultLibrary;

  late final storage = LibraryStorage(store, preferences, defaultLibrary);
  late final covers = Covers();
  late final importer = BookImporter(storage, covers);
  late final translations = TranslationService(db, preferences);
  late final syncStore = SyncStore(storage);
  late final receiver = LanReceiver(syncStore);
  late final client = LanClient(syncStore);
  final syncBusy = ValueNotifier(false);
  Future<void> Function()? flushReader;

  Future<void> loadFonts() async {
    for (final font in preferences.customFonts) {
      final file = File(p.join(fonts.path, p.basename(font)));
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        await (FontLoader(
          font,
        )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      }
    }
  }

  Future<void> importFont(String path) async {
    final file = File(path);
    if (await file.length() > 25 * 1024 * 1024) {
      throw const FormatException('字体文件过大');
    }
    final data = await file.readAsBytes();
    final family = 'font_${sha1.convert(data)}';
    if (!preferences.customFonts.contains(family)) {
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(data)))).load();
      await LibraryStorage.writeFile(
        File(p.join(fonts.path, family)),
        Stream.value(data),
      );
      await preferences.setString(
        'fontName:$family',
        p.basenameWithoutExtension(path),
      );
      await preferences.setString(
        'customFonts',
        jsonEncode([...preferences.customFonts, family]),
      );
    }
    await preferences.setString('font', family);
  }
}

class ReaderApp extends ConsumerStatefulWidget {
  const ReaderApp({super.key});
  @override
  ConsumerState<ReaderApp> createState() => _ReaderAppState();
}

class _ReaderAppState extends ConsumerState<ReaderApp> with WindowListener {
  late final AppServices _services = ref.read(servicesProvider);
  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const Home()),
      GoRoute(
        path: '/read/:hash',
        builder: (context, state) =>
            ReaderEntry(hash: state.pathParameters['hash']!),
      ),
    ],
  );
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    if (Platform.isWindows) {
      windowManager.addListener(this);
      unawaited(windowManager.setPreventClose(true));
    }
  }

  @override
  void dispose() {
    if (Platform.isWindows) windowManager.removeListener(this);
    _router.dispose();
    super.dispose();
  }

  @override
  void onWindowClose() async {
    if (_closing) return;
    _closing = true;
    try {
      await _services.flushReader?.call();
    } finally {
      await _services.receiver.close();
      await windowManager.setPreventClose(false);
      await windowManager.close();
    }
  }

  @override
  void onWindowBlur() {
    final flush = _services.flushReader;
    if (flush != null) unawaited(flush());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _services.preferences,
    builder: (context, _) => MaterialApp.router(
      title: '页间 · 离线阅读器',
      debugShowCheckedModeBanner: false,
      theme: readerTheme(_services.preferences.palette),
      routerConfig: _router,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    ),
  );
}
