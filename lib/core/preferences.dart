import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

enum ReaderPalette { paper, sepia, ink }

enum PageMotion { slide, scroll, instant }

class Preferences extends ChangeNotifier {
  Preferences(this._store);

  final SharedPreferences _store;

  static Future<Preferences> load() async {
    final prefs = Preferences(await SharedPreferences.getInstance());
    if (prefs._store.getString('deviceId') == null) {
      await prefs.setString('deviceId', const Uuid().v4());
    }
    return prefs;
  }

  String get deviceId => string('deviceId');
  ReaderPalette get palette =>
      ReaderPalette.values.byName(string('palette', ReaderPalette.sepia.name));
  PageMotion get motion =>
      PageMotion.values.byName(string('motion', PageMotion.slide.name));
  bool get dualPage => flag('dualPage');
  double get fontSize => number('fontSize', 19);
  double get lineHeight => number('lineHeight', 1.65);
  double get paragraphGap => number('paragraphGap', 12);
  double get margin => number('margin', 26);
  String get font => string('font');

  String string(String key, [String fallback = '']) =>
      _store.getString(key) ?? fallback;
  bool flag(String key, [bool fallback = false]) =>
      _store.getBool(key) ?? fallback;
  double number(String key, double fallback) =>
      _store.getDouble(key) ?? fallback;

  List<String> get customFonts {
    final stored = jsonDecode(string('customFonts', '[]')) as List;
    return stored.cast<String>();
  }

  Future<void> setString(String key, String value) async {
    if (!await _store.setString(key, value)) {
      await _store.reload();
      throw StateError("无法保存应用设置");
    }
    notifyListeners();
  }

  Future<void> setFlag(String key, bool value) async {
    await _store.setBool(key, value);
    notifyListeners();
  }

  Future<void> setNumber(String key, double value) async {
    await _store.setDouble(key, value);
    notifyListeners();
  }
}
