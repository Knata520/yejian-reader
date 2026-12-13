import 'dart:async';

import 'package:flutter/foundation.dart';

class ReaderLocation {
  const ReaderLocation(this.locator, this.percent);
  final String locator;
  final double percent;
}

class ReaderSelection {
  const ReaderSelection(this.text, this.context, this.locator);
  final String text;
  final String context;
  final String locator;
}

class ContentsEntry {
  const ContentsEntry(this.label, this.locator, [this.depth = 0]);
  final String label;
  final String locator;
  final int depth;
}

class ReaderCommands {
  ReaderCommands({this.onTapCenter});

  final VoidCallback? onTapCenter;
  FutureOr<void> Function(int direction)? turn;
  FutureOr<void> Function(String locator)? jump;
  VoidCallback? clearSelection;
}
