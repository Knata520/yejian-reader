import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fast_gbk/fast_gbk.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

class TxtSection {
  const TxtSection(this.title, this.start, this.end);
  final String title;
  final int start;
  final int end;
}

class TxtDocument {
  const TxtDocument(this.text, this.sections, this.outline, this._surrogates);

  final String text;
  final List<TxtSection> sections;
  final List<TxtSection> outline;
  final List<int> _surrogates;

  static Future<TxtDocument> open(String path) => compute(_load, path);

  static TxtDocument _load(String path) => parse(File(path).readAsBytesSync());

  static TxtDocument parse(Uint8List bytes) {
    final text = decodeTxt(bytes);
    if (text.isEmpty) throw const FormatException('TXT 文件为空');
    final surrogatePositions = <int>[];
    for (var i = 1; i < text.length; i++) {
      final char = text.codeUnitAt(i);
      if (char >= 0xdc00 && char <= 0xdfff) {
        final prev = text.codeUnitAt(i - 1);
        if (prev >= 0xd800 && prev <= 0xdbff) surrogatePositions.add(i);
      }
    }

    final titles = RegExp(
      r'^[ \t　]*(?:第\s*[零〇一二三四五六七八九十百千万两0-9]{1,12}\s*[章节卷回部篇集].{0,80}|(?:chapter|part|book)\s+[0-9ivxlcdm]+(?:[\s.:：-].{0,80})?|序章|楔子|前言|后记|尾声)[ \t　\r]*$',
      caseSensitive: false,
      multiLine: true,
    ).allMatches(text).toList();
    final starts = <(int, String)>[
      if (titles.isEmpty || titles.first.start > 0)
        (0, titles.isEmpty ? '正文' : '序言'),
      for (final match in titles) (match.start, match[0]!.trim()),
    ];
    final outline = <TxtSection>[];
    final sections = <TxtSection>[];
    for (var i = 0; i < starts.length; i++) {
      final (start, title) = starts[i];
      final end = i + 1 == starts.length ? text.length : starts[i + 1].$1;
      outline.add(TxtSection(title, start, end));
      // Keep an unusually long chapter bounded even if it contains one line.
      var cursor = start;
      while (end - cursor > 18000) {
        var split = text.lastIndexOf('\n', cursor + 16000) + 1;
        if (split < cursor + 8000) split = cursor + 16000;
        if (_lowSurrogate(text.codeUnitAt(split))) split--;
        sections.add(TxtSection(title, cursor, split));
        cursor = split;
      }
      sections.add(TxtSection(title, cursor, end));
    }
    return TxtDocument(text, sections, outline, surrogatePositions);
  }

  static bool _lowSurrogate(int code) => code >= 0xdc00 && code <= 0xdfff;

  static String decodeTxt(Uint8List bytes) {
    if (bytes.length > 1) {
      final bom = bytes[0] * 256 + bytes[1];
      if (bom == 0xfffe || bom == 0xfeff) {
        return _utf16(bytes, littleEndian: bom == 0xfffe, start: 2);
      }
    }
    var evenZero = 0;
    var oddZero = 0;
    final sample = math.min(bytes.length, 1024);
    for (var i = 0; i < sample; i++) {
      if (bytes[i] != 0) continue;
      if (i.isEven) {
        evenZero++;
      } else {
        oddZero++;
      }
    }
    if (bytes.length.isEven &&
        sample >= 4 &&
        math.max(evenZero, oddZero) > sample / 5 &&
        math.min(evenZero, oddZero) * 4 < math.max(evenZero, oddZero)) {
      return _utf16(bytes, littleEndian: oddZero > evenZero);
    }
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return gbk.decode(bytes, allowMalformed: true);
    }
  }

  static String _utf16(
    Uint8List bytes, {
    required bool littleEndian,
    int start = 0,
  }) {
    final pairs = (bytes.length - start) ~/ 2;
    final view = ByteData.sublistView(bytes, start);
    final units = Uint16List(pairs);
    for (var i = 0; i < pairs; i++) {
      units[i] = view.getUint16(
        i * 2,
        littleEndian ? Endian.little : Endian.big,
      );
    }
    return String.fromCharCodes(units);
  }

  int _before(List<int> values, int offset) {
    var low = 0;
    var high = values.length;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (values[mid] < offset) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  int scalarAt(int unit) => unit - _before(_surrogates, unit);
  String locator(int unit) => 'char:${scalarAt(unit)}';

  int offset(String locator) {
    final wanted = (int.tryParse(locator.split(':').last) ?? 0).clamp(
      0,
      scalarAt(text.length) - 1,
    );
    var low = wanted;
    var high = math.min(text.length, wanted + _surrogates.length);
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (scalarAt(mid) <= wanted) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    final unit = math.max(0, low - (scalarAt(low) > wanted ? 1 : 0));
    return unit < text.length && _lowSurrogate(text.codeUnitAt(unit))
        ? math.max(0, unit - 1)
        : unit;
  }

  int sectionAt(int offset) {
    var low = 0;
    var high = sections.length - 1;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (sections[mid].end <= offset) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }
}

class TxtPage {
  const TxtPage(this.start, this.end);
  final int start;
  final int end;
}

class TxtPaginator {
  TxtPaginator(
    this.document,
    this.style,
    this.width,
    this.height,
    this.gap,
    this.textScaler,
  );
  final TxtDocument document;
  final TextStyle style;
  final double width;
  final double height;
  final double gap;
  final TextScaler textScaler;
  final Map<int, List<TxtPage>> _cache = {};

  TextSpan span(String text) {
    final parts = text.split('\n');
    return TextSpan(
      style: style,
      children: [
        for (var i = 0; i < parts.length; i++)
          TextSpan(
            text: parts[i],
            children: [
              if (i < parts.length - 1)
                TextSpan(
                  text: '\n',
                  style: TextStyle(
                    height: (style.height ?? 1) + gap / (style.fontSize ?? 18),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  List<TxtPage> chapter(int index) {
    if (_cache.containsKey(index)) return _cache[index]!;
    _cache.removeWhere((key, _) => (key - index).abs() > 1);
    final section = document.sections[index];
    final pages = <TxtPage>[];
    var start = section.start;
    while (start < section.end) {
      final limit = math.min(section.end, start + 2200);
      var end = math.min(limit, _pageEnd(start, limit));
      if (end < document.text.length &&
          TxtDocument._lowSurrogate(document.text.codeUnitAt(end))) {
        end--;
      }
      if (end <= start) {
        final scalar = document.text.runesAt(start);
        end = start + scalar;
      }
      pages.add(TxtPage(start, end));
      start = end;
    }
    return _cache[index] = pages;
  }

  int _pageEnd(int start, int limit) {
    final painter = TextPainter(
      text: span(document.text.substring(start, limit)),
      textScaler: textScaler,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    try {
      if (painter.height <= height) return limit;
      final lines = painter.computeLineMetrics();
      final hidden = lines.indexWhere(
        (line) => line.baseline + line.descent > height,
      );
      if (hidden < 0) return limit;
      final line = lines[math.max(0, hidden)];
      final position = painter.getPositionForOffset(
        Offset(line.left + line.width / 2, line.baseline),
      );
      final boundary = painter.getLineBoundary(position);
      return start + (hidden == 0 ? math.max(1, boundary.end) : boundary.start);
    } finally {
      painter.dispose();
    }
  }

  TxtPage at(int offset) {
    final pages = chapter(document.sectionAt(offset));
    return pages.firstWhere(
      (page) => page.end > offset,
      orElse: () => pages.last,
    );
  }

  TxtPage? adjacent(TxtPage page, int direction) {
    if (direction > 0) {
      return page.end >= document.text.length ? null : at(page.end);
    }
    return page.start == 0 ? null : at(page.start - 1);
  }
}

extension on String {
  int runesAt(int index) {
    final value = codeUnitAt(index);
    return value >= 0xd800 && value <= 0xdbff && index + 1 < length ? 2 : 1;
  }
}
