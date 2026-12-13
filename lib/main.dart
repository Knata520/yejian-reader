import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:window_manager/window_manager.dart';

import 'app.dart';
import 'core/preferences.dart';
import 'data/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows) {
    await windowManager.ensureInitialized();
    await windowManager.setTitle('页间 · 离线阅读器');
    await windowManager.setMinimumSize(const Size(520, 470));
  }
  runApp(const Bootstrap());
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late final Future<AppServices> _startup = _open();

  Future<AppServices> _open() async {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    final preferences = await Preferences.load();
    final db = ReaderDatabase.open(
      File(p.join(directory.path, 'library.sqlite')),
    );
    final services = AppServices(db, preferences, directory);
    await services.loadFonts();
    // PDFium is also used from the import path, before a PDF widget is built.
    await pdfrxFlutterInitialize();
    await services.storage.recoverInterruptedRemoval();
    return services;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<AppServices>(
    future: _startup,
    builder: (context, snapshot) {
      if (snapshot.data case final services?) {
        return ProviderScope(
          overrides: [servicesProvider.overrideWithValue(services)],
          child: const ReaderApp(),
        );
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: snapshot.hasError
                ? SelectableText(
                    '无法启动阅读器\n${snapshot.error}',
                    textAlign: TextAlign.center,
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    },
  );
}
