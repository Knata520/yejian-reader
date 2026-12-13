import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offline_reader/app.dart';
import 'package:offline_reader/core/preferences.dart';
import 'package:offline_reader/core/theme.dart';
import 'package:offline_reader/data/database.dart';
import 'package:offline_reader/reader/reader_engine.dart';
import 'package:offline_reader/reader/reader_page.dart';
import 'package:offline_reader/reader/txt_reader.dart';
import 'package:offline_reader/services/lan_sync.dart';
import 'package:offline_reader/services/sync_store.dart';
import 'package:offline_reader/services/translation.dart';
import 'package:offline_reader/ui/book_card.dart';
import 'package:offline_reader/ui/home.dart';
import 'package:offline_reader/ui/library.dart';
import 'package:offline_reader/ui/settings.dart';
import 'package:offline_reader/ui/sync_page.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const hash = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

Book sample({bool finished = false, bool local = true}) => Book(
  id: 1,
  uuid: 'book',
  fileHash: hash,
  title: '离线阅读测试',
  author: '作者',
  format: 'txt',
  hasLocalFile: local,
  finished: finished,
  addedAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  deleted: false,
  finishedOverride: 0,
);

Future<AppServices> services({
  bool receiving = false,
  bool controlled = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await Preferences.load();
  final root = await Directory.systemTemp.createTemp('reader-widgets-');
  final database = ReaderDatabase(NativeDatabase.memory());
  addTearDown(() async {
    await database.close();
    await root.delete(recursive: true);
  });
  if (receiving) return _ReceivingServices(database, prefs, root);
  if (controlled) return _ControlledServices(database, prefs, root);
  return AppServices(database, prefs, root);
}

Widget withServices(AppServices app, Widget page) => ProviderScope(
  overrides: [servicesProvider.overrideWithValue(app)],
  child: MaterialApp(
    theme: ThemeData(splashFactory: InkRipple.splashFactory),
    home: page,
  ),
);

class _ReceivingServices extends AppServices {
  _ReceivingServices(super.db, super.preferences, super.root);

  late final LanReceiver _receiver = _ActiveReceiver(syncStore);

  @override
  LanReceiver get receiver => _receiver;
}

class _ActiveReceiver extends LanReceiver {
  _ActiveReceiver(super.store) {
    code = '123456';
    expires = DateTime(2026, 12, 10, 21);
  }

  @override
  int get port => 47800;
  @override
  Future<List<String>> addresses() async => ['192.168.1.20'];
}

class _ControlledServices extends AppServices {
  _ControlledServices(super.db, super.preferences, super.root);

  late final _client = _ControlledClient(syncStore);
  late final _translations = _ControlledTranslations(db, preferences);

  @override
  _ControlledClient get client => _client;
  @override
  _ControlledTranslations get translations => _translations;
}

class _ControlledClient extends LanClient {
  _ControlledClient(super.store) {
    peer = LanPeer('127.0.0.1', 47800, code: '123456');
  }

  final finished = Completer<void>();

  @override
  bool canPull(String hash) => true;

  @override
  Future<void> pull(String hash, {void Function(PullProgress)? onProgress}) {
    onProgress?.call((
      current: 1,
      total: 1,
      title: sample().title,
      receivedBytes: 3 << 20,
      totalBytes: 12 << 20,
    ));
    return finished.future;
  }

  @override
  Future<int> pullAll({void Function(PullProgress)? onProgress}) async {
    onProgress?.call((
      current: 2,
      total: 5,
      title: '测试卷',
      receivedBytes: 6 << 20,
      totalBytes: 12 << 20,
    ));
    await finished.future;
    return 5;
  }
}

class _ControlledTranslations extends TranslationService {
  _ControlledTranslations(super.db, super.prefs);

  final requests = <(TranslationMode, bool)>[];

  @override
  Stream<String> translate(
    String text, {
    String context = '',
    TranslationMode mode = TranslationMode.literal,
    bool forceRefresh = false,
  }) {
    requests.add((mode, forceRefresh));
    final translation = List.filled(60, '试读内容').join('\n');
    return Stream.value(
      mode == TranslationMode.analysis
          ? '【原文】\n模型复述\n【译文】\n$translation'
          : translation,
    );
  }
}

void main() {
  testWidgets('划词按钮位置固定，复制区域含原文与译文，使用结果区刷新图标重译', (tester) async {
    final app =
        (await tester.runAsync(() => services(controlled: true)))!
            as _ControlledServices;
    final file = app.storage.bookFile(hash, 'txt');
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: ReadingPage(app: app, book: sample(), file: file, progress: null),
      ),
    );
    final bar = tester.widget<AppBar>(find.byType(AppBar));
    expect(bar.toolbarHeight, 40);
    expect(bar.titleSpacing, 4);
    for (final button in [
      bar.leading! as IconButton,
      ...bar.actions!.cast<IconButton>(),
    ]) {
      expect(button.iconSize, 20);
      expect(button.visualDensity, VisualDensity.compact);
    }
    final bottom = tester
        .widget<Scaffold>(find.byType(Scaffold))
        .bottomNavigationBar!;
    final bottomFinder = find.byWidget(bottom);
    expect(tester.getSize(bottomFinder).height, 36);
    expect(
      find.descendant(
        of: bottomFinder,
        matching: find.textContaining(RegExp(r'^\d{2}:\d{2}$')),
      ),
      findsOneWidget,
    );
    expect(
      tester.getCenter(find.text('0.0%')).dx,
      tester.getCenter(bottomFinder).dx,
    );
    final reader = tester.widget<TxtReader>(find.byType(TxtReader));
    reader.onSelection(const ReaderSelection('緊迫', '前后句', 'char:0'));
    await tester.pump();
    final analysis = find.text('词法解析');
    final refresh = find.byTooltip('重译');
    expect(analysis, findsOneWidget);
    expect(refresh, findsNothing);
    final actions = [
      for (final label in ['翻译', '词法解析', '复制', '摘录']) find.text(label),
      find.byIcon(Icons.close),
    ];
    final positions = actions.map(tester.getCenter).toList();
    expect(positions.map((point) => point.dy).toSet(), hasLength(1));
    expect(
      find.ancestor(of: analysis, matching: find.byType(Row)).first,
      findsOneWidget,
    );
    final results = find.ancestor(
      of: find.byType(SelectableText),
      matching: find.byType(SingleChildScrollView),
    );
    double resultHeight() => tester.getSize(results).height;
    await tester.tap(analysis);
    await tester.pump();
    await tester.pump();
    expect(actions.map(tester.getCenter), orderedEquals(positions));
    final result = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .data!;
    expect(result, startsWith('【原文】\n緊迫\n\n【译文】\n'));
    expect('【原文】'.allMatches(result), hasLength(1));
    expect(
      find.descendant(of: refresh, matching: find.byIcon(Icons.refresh)),
      findsOneWidget,
    );
    expect(tester.getTopRight(refresh), tester.getTopRight(results));
    expect(
      tester.widget<SingleChildScrollView>(results).padding!.horizontal,
      greaterThan(tester.getSize(refresh).width),
    );
    expect(resultHeight(), 600 * .45);
    await tester.tap(refresh);
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('翻译'));
    await tester.pump();
    await tester.pump();
    expect(resultHeight(), 600 * .30);
    expect(actions.map(tester.getCenter), orderedEquals(positions));
    expect(app.translations.requests, [
      (TranslationMode.analysis, false),
      (TranslationMode.analysis, true),
      (TranslationMode.literal, false),
    ]);
    var clears = 0;
    reader.commands.clearSelection = () => clears++;
    await tester.tap(find.byTooltip('关闭划词卡片'));
    await tester.pump();
    expect(clears, 1);
    reader.onSelection(const ReaderSelection('緊迫', '前后句', 'char:0'));
    await tester.pump();
    await tester.tap(find.byTooltip('下一页'));
    await tester.pump();
    expect(clears, 2);
    expect(analysis, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('安卓浮层顶栏显隐不重排正文，挖孔避让、底栏和窄屏划词按钮保持稳定', (tester) async {
    final app =
        (await tester.runAsync(() => services(controlled: true)))!
            as _ControlledServices;
    final file = app.storage.bookFile(hash, 'txt');
    tester.view.padding = const FakeViewPadding(top: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 24);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: ReadingPage(app: app, book: sample(), file: file, progress: null),
      ),
    );
    final engine = find.byType(TxtReader);
    final reader = tester.widget<TxtReader>(engine);
    final original = tester.getRect(engine);
    expect(original.top, 24 / tester.view.devicePixelRatio);
    Finder bottom() => find.byWidget(
      tester.widget<Scaffold>(find.byType(Scaffold)).bottomNavigationBar!,
    );
    final bottomRect = tester.getRect(bottom());
    expect(bottomRect.height, 36);
    Finder time() => find.descendant(
      of: bottom(),
      matching: find.textContaining(RegExp(r'^\d{2}:\d{2}$')),
    );
    final toolbar = find.byType(AppBar);
    final back = find.byTooltip('返回书库');
    expect(tester.getRect(toolbar).bottom, lessThanOrEqualTo(0));

    Future<void> settleToolbar() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
    }

    Future<void> centerTap() async {
      reader.commands.onTapCenter!.call();
      await settleToolbar();
      expect(tester.getRect(engine), original);
      expect(tester.getRect(bottom()), bottomRect);
      expect(time(), findsOneWidget);
    }

    await centerTap();
    expect(back.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(toolbar).dy, original.top);
    await centerTap();
    expect(back.hitTestable(), findsNothing);
    await centerTap();
    await tester.tap(find.byTooltip('下一页'));
    await settleToolbar();
    expect(back.hitTestable(), findsNothing);
    await centerTap();
    reader.onSelection(const ReaderSelection('緊迫', '前后句', 'char:0'));
    await settleToolbar();
    expect(back.hitTestable(), findsNothing);

    final actions = [
      for (final label in ['翻译', '词法解析', '复制', '摘录']) find.text(label),
      find.byTooltip('关闭划词卡片'),
    ];
    final rects = actions.map(tester.getRect).toList();
    expect(rects.map((rect) => rect.center.dy).toSet(), hasLength(1));
    expect(rects.every((rect) => rect.left >= 0 && rect.right <= 360), isTrue);
    await tester.tap(find.text('词法解析'));
    await tester.pump();
    await tester.pump();
    expect(actions.map(tester.getRect), orderedEquals(rects));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('同步页在拉取中显示批量书名、字节数及确定性进度', (tester) async {
    final app =
        (await tester.runAsync(() => services(controlled: true)))!
            as _ControlledServices;
    addTearDown(app.client.dispose);
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      withServices(app, const Scaffold(body: SyncPage())),
    );
    final pull = find.text('拉取全部缺失书籍');
    await tester.tap(pull);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('正在拉取 2/5 · 测试卷（6.0 / 12.0 MB）'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      .3,
    );
    app.client.finished.complete();
    await tester.pumpAndSettle();
    expect(find.text('已拉取 5 本缺失书籍'), findsOneWidget);
  });

  testWidgets('书库在拉取中显示单本进度并在失败后清除进度条', (tester) async {
    final app = (await tester.runAsync(() async {
      final app = await services(controlled: true) as _ControlledServices;
      await app.db
          .into(app.db.books)
          .insert(sample(local: false).toCompanion(false));
      return app;
    }))!;
    addTearDown(app.client.dispose);
    await tester.pumpWidget(
      withServices(app, Scaffold(body: LibraryPage(onSync: () {}))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BookCover));
    await tester.pumpAndSettle();
    await tester.tap(find.text('拉取本体'));
    await tester.pumpAndSettle();
    expect(find.text('正在拉取 1/1 · 离线阅读测试（3.0 / 12.0 MB）'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      .25,
    );
    app.client.finished.completeError(StateError('连接中断'));
    await tester.pumpAndSettle();
    expect(find.byType(PullProgressIndicator), findsNothing);
    expect(find.textContaining('连接中断'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('同步封面即时替换缺失占位与已经解码的图片', (tester) async {
    final app = (await tester.runAsync(services))!;
    final book = sample().copyWith(coverFileName: const Value('$hash.jpg'));
    final file = app.storage.coverFile(hash);
    final revision = app.storage.coverRevision(hash);
    await tester.runAsync(() async {
      await app.db.into(app.db.books).insert(book.toCompanion(false));
      await tester.pumpWidget(
        MaterialApp(
          home: BookCover(book: book, cover: file, coverRevision: revision),
        ),
      );
      await precacheImage(
        FileImage(file),
        tester.element(find.byType(BookCover)),
        onError: (_, _) {},
      );
    });
    await tester.pumpAndSettle();
    expect(find.text(book.title), findsOneWidget);

    for (final width in [2, 3]) {
      final png = image.encodePng(image.Image(width: width, height: 1));
      await tester.runAsync(() async {
        await app.syncStore.receiveCover(
          hash,
          sha1.convert(png).toString(),
          Stream.value(png),
        );
        await tester.pump();
        await precacheImage(
          FileImage(file),
          tester.element(find.byType(BookCover)),
        );
      });
      await tester.pumpAndSettle();
      expect(
        tester.widget<RawImage>(find.byType(RawImage)).image?.width,
        width,
      );
      expect(find.text(book.title), findsNothing);
    }
    expect(revision.value, 2);
  });

  testWidgets('系列搜索压紧网格、按作者筛选并在打开系列时清空输入', (tester) async {
    final app = (await tester.runAsync(() async {
      final app = await services();
      await app.store.saveSeries('星图');
      await app.store.saveSeries('航线');
      final groups = await app.store.watchSeries().first;
      final group = groups.singleWhere((item) => item.name == '航线');
      final book = sample().copyWith(seriesUuid: Value(group.uuid));
      await app.db.into(app.db.books).insert(book.toCompanion(false));
      return app;
    }))!;
    await tester.pumpWidget(
      withServices(app, Scaffold(body: LibraryPage(onSync: () {}))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('系列'));
    await tester.pumpAndSettle();
    expect(find.byType(SeriesStack), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), '无匹配');
    await tester.pumpAndSettle();
    expect(find.text('没有符合条件的系列'), findsOneWidget);
    expect(find.byType(SliverGrid), findsNothing);
    await tester.enterText(find.byType(TextField), ' 作者 ');
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SliverGrid>(find.byType(SliverGrid))
          .delegate
          .estimatedChildCount,
      1,
    );
    expect(find.text('航线'), findsOneWidget);
    expect(find.text('星图'), findsNothing);
    await tester.tap(find.text('航线'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(find.byType(BookCover), findsOneWidget);
    expect(
      tester.widget<BookCover>(find.byType(BookCover)).book.fileHash,
      hash,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('接收已启动时恢复二维码，跨 720 像素保留同步页面', (tester) async {
    final app = (await tester.runAsync(() => services(receiving: true)))!;
    await tester.binding.setSurfaceSize(const Size(700, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(withServices(app, const Home()));
    await tester.tap(find.text('局域网'));
    await tester.pumpAndSettle();
    final code = find.textContaining(app.receiver.code);
    expect(code, findsOneWidget);
    final syncState = tester.state(find.byType(SyncPage));
    final qrState = tester.state(find.byType(QrImageView));
    for (final width in [800.0, 700.0]) {
      await tester.binding.setSurfaceSize(Size(width, 720));
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(SyncPage)), same(syncState));
      expect(code, findsOneWidget);
      expect(tester.state(find.byType(QrImageView)), same(qrState));
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('保存空白 OpenAI 配置时使用默认地址和模型', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    final app = (await tester.runAsync(() async {
      final app = await services();
      await app.preferences.setString('openAiBase', 'https://example.invalid');
      await app.preferences.setString('openAiModel', 'other-model');
      return app;
    }))!;
    await tester.pumpWidget(
      withServices(app, const Scaffold(body: SettingsPage())),
    );
    final tile = find.text('OpenAI 兼容接口');
    await tester.scrollUntilVisible(
      tile,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Base URL'), '  ');
    await tester.enterText(find.widgetWithText(TextField, 'Model'), '');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(app.preferences.string('openAiBase'), 'https://api.openai.com/v1');
    expect(app.preferences.string('openAiModel'), 'gpt-4o-mini');
  });

  testWidgets('封面角标、缺文件提示、进度条与系列计数', (tester) async {
    final file = File('no-cover.jpg');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SizedBox(
                width: 140,
                height: 175,
                child: BookCover(
                  book: sample(finished: true, local: false),
                  cover: file,
                ),
              ),
              SizedBox(
                width: 140,
                height: 175,
                child: BookCover(book: sample(), cover: file, progress: .35),
              ),
              SeriesStack(
                name: '系列一',
                books: [sample(finished: true), sample()],
                coverFor: (_) => file,
                onOpen: () {},
                onMenu: () {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('已读完'), findsOneWidget);
    expect(find.byTooltip('待拉取'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      .35,
    );
    expect(find.text('已读 1/2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('三套主题应用背景和文字色', (tester) async {
    for (final palette in ReaderPalette.values) {
      final theme = readerTheme(palette);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: Text('阅读')),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.text('阅读'));
      final (bg, fg) = readingColors(palette);
      expect(Theme.of(context).scaffoldBackgroundColor, bg);
      expect(Theme.of(context).colorScheme.onSurface, fg);
    }
  });

  testWidgets('冲突面板要求选定本机或对端后才能确认', (tester) async {
    final local = ReadingProgress(
      bookHash: hash,
      locator: 'char:10',
      percent: .1,
      deviceId: 'a',
      updatedAt: DateTime.utc(2026),
      revision: 'a1',
    );
    final other = local.copyWith(
      locator: 'char:30',
      percent: .3,
      deviceId: 'b',
      revision: 'b1',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: ConflictDialog(
          conflicts: [ProgressConflict(hash, local, other)],
          titles: const {hash: '试读'},
        ),
      ),
    );
    final button = find.widgetWithText(FilledButton, '确认同步');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.tap(find.textContaining('对端 30.0%'));
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  });
}
