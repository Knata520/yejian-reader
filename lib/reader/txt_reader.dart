import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show SelectedContent;
import 'package:material_ui/material_ui.dart';

import '../core/preferences.dart';
import 'reader_engine.dart';
import 'txt_document.dart';

class TxtReader extends StatefulWidget {
  const TxtReader({
    super.key,
    required this.path,
    required this.initial,
    required this.preferences,
    required this.commands,
    required this.onLocation,
    required this.onContents,
    required this.onSelection,
  });
  final String path;
  final String initial;
  final Preferences preferences;
  final ReaderCommands commands;
  final ValueChanged<ReaderLocation> onLocation;
  final ValueChanged<List<ContentsEntry>> onContents;
  final ValueChanged<ReaderSelection?> onSelection;

  @override
  State<TxtReader> createState() => _TxtReaderState();
}

class _TxtReaderState extends State<TxtReader> {
  late final Future<TxtDocument> _loading;
  TxtDocument? _document;
  TxtPaginator? _paginator;
  late int _anchor;
  int _direction = 1;
  bool _dual = false;
  Object? _geometry;
  double _pageHeight = 0;
  final _scroll = ScrollController();
  final _scrollPages = <int, TxtPage>{};
  int _lastSlot = 0;
  int _minSlot = 0;
  int _maxSlot = 0;
  late int _scrollOrigin;
  PointerDownEvent? _press;
  bool _pressMoved = false;
  bool _hasSelection = false;
  bool _pressedWithSelection = false;
  DateTime _lastWheel = DateTime(2000);
  int? _publishedEnd;

  @override
  void initState() {
    super.initState();
    _loading = TxtDocument.open(widget.path).then((document) {
      _document = document;
      _anchor = document.offset(widget.initial);
      _scrollOrigin = _anchor;
      if (mounted) {
        widget.onContents([
          for (final chapter in document.outline)
            ContentsEntry(chapter.title, document.locator(chapter.start)),
        ]);
      }
      return document;
    });
    widget.commands.turn = _turn;
    widget.commands.jump = (locator) {
      final document = _document;
      if (document != null) _go(document.offset(locator));
    };
    _scroll.addListener(_scrolling);
  }

  @override
  void dispose() {
    widget.commands.turn = null;
    widget.commands.jump = null;
    _scroll.dispose();
    super.dispose();
  }

  void _publish(int start, int end) {
    final doc = _document!;
    final percent = doc.text.length == end ? 1.0 : start / doc.text.length;
    _publishedEnd = end;
    widget.onLocation(ReaderLocation(doc.locator(start), percent));
  }

  void _go(int offset) {
    _hasSelection = false;
    setState(() {
      _anchor = offset;
      _scrollOrigin = offset;
      _resetScrollPages();
      _lastSlot = 0;
      _geometry = null;
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
    widget.onSelection(null);
  }

  void _turn(int direction) {
    final paginator = _paginator;
    if (paginator == null) return;
    _direction = direction;
    final current = paginator.at(_anchor);
    var next = paginator.adjacent(current, direction);
    if (_dual && next != null) {
      next =
          paginator.adjacent(next, direction) ?? (direction < 0 ? next : null);
    }
    if (next != null) _go(next.start);
  }

  void _resetScrollPages() {
    _scrollPages.clear();
    _minSlot = _maxSlot = 0;
  }

  TxtPage? _scrollPage(int index) {
    if (_scrollPages[index] case final existing?) return existing;
    final paginator = _paginator!;
    _scrollPages.putIfAbsent(0, () => paginator.at(_scrollOrigin));
    final sign = index < 0 ? -1 : 1;
    final start = sign < 0 ? _minSlot : _maxSlot;
    var current = _scrollPages[start]!;
    for (var step = start + sign; (step - index) * sign <= 0; step += sign) {
      final next = _scrollPages[step] ?? paginator.adjacent(current, sign);
      if (next == null) return null;
      _scrollPages[step] = next;
      if (sign < 0) {
        _minSlot = step;
      } else {
        _maxSlot = step;
      }
      current = next;
    }
    return current;
  }

  void _scrolling() {
    if (_scrollPages.isEmpty || !_scroll.hasClients) return;
    final slot = (_scroll.offset / _pageHeight).floor();
    if (_lastSlot == slot) return;
    final page = _scrollPage(slot);
    if (page == null) return;
    _lastSlot = slot;
    _anchor = page.start;
    _publish(page.start, page.end);
  }

  void _pointerDown(PointerDownEvent event) {
    _press = event.kind == PointerDeviceKind.touch ? event : null;
    _pressMoved = false;
    _pressedWithSelection = _hasSelection;
  }

  void _pointerMove(PointerMoveEvent event) {
    final press = _press;
    if (press != null &&
        press.pointer == event.pointer &&
        (event.localPosition - press.localPosition).distance >= 12) {
      _pressMoved = true;
    }
  }

  void _pointerCancel(PointerCancelEvent event) {
    if (event.pointer == _press?.pointer) _press = null;
  }

  void _pointerUp(PointerUpEvent event, double width, {required bool swipes}) {
    final press = _press;
    if (press == null || press.pointer != event.pointer) return;
    _press = null;
    if (_pressedWithSelection || _hasSelection) return;
    final previous = press.localPosition;
    final delta = event.localPosition - previous;
    final millis = (event.timeStamp - press.timeStamp).inMilliseconds;
    if (millis > 360) return;
    if (swipes && delta.dx.abs() > 70 && delta.dy.abs() < 60) {
      _turn(delta.dx < 0 ? 1 : -1);
    } else if (!_pressMoved && delta.distance < 12) {
      final fraction = previous.dx / width;
      if (fraction < .16 || fraction > .84) {
        _turn(fraction < .16 ? -1 : 1);
      } else {
        widget.commands.onTapCenter?.call();
      }
    }
  }

  void _select(SelectedContent? selected, TxtPage page, int? start) {
    final text = selected?.plainText.trim() ?? '';
    _hasSelection = text.isNotEmpty;
    if (text.isEmpty) {
      widget.onSelection(null);
      return;
    }
    final doc = _document!;
    final pageText = doc.text.substring(page.start, page.end);
    final found = start ?? pageText.indexOf(text);
    final offset = found < 0 ? page.start : page.start + found;
    final surroundings = doc.text.substring(
      math.max(0, offset - 120),
      math.min(doc.text.length, offset + text.length + 120),
    );
    widget.onSelection(
      ReaderSelection(text, surroundings, doc.locator(offset)),
    );
  }

  Widget _text(TxtPage page, double width, double height, double inset) {
    return SizedBox(
      width: width,
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: inset,
          vertical: widget.preferences.motion == PageMotion.scroll ? 0 : 8,
        ),
        child: _SelectableTxtPage(
          key: ValueKey(page.start),
          span: _paginator!.span(
            _document!.text.substring(page.start, page.end),
          ),
          onSelection: (value, start) => _select(value, page, start),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<TxtDocument>(
    future: _loading,
    builder: (context, snap) {
      if (snap.hasError) {
        return Center(
          child: Text('无法打开 TXT\n${snap.error}', textAlign: TextAlign.center),
        );
      }
      if (!snap.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final doc = snap.data!;
      return LayoutBuilder(
        builder: (context, size) {
          final prefs = widget.preferences;
          final scrolling = prefs.motion == PageMotion.scroll;
          _dual = !scrolling && prefs.dualPage && size.maxWidth >= 900;
          final total = math.min(size.maxWidth, _dual ? 1440.0 : 760.0);
          final column = total / (_dual ? 2 : 1);
          final inset = math.min(prefs.margin, column / 5);
          final h = math.max(40.0, size.maxHeight);
          final style = TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontFamily: prefs.font.isEmpty ? null : prefs.font,
            fontSize: prefs.fontSize,
            height: prefs.lineHeight,
          );
          final scaler = MediaQuery.textScalerOf(context);
          final layout = (
            column,
            inset,
            h,
            style,
            prefs.motion,
            prefs.paragraphGap,
            scaler,
          );
          if (_geometry != layout) {
            _geometry = layout;
            _paginator = TxtPaginator(
              doc,
              style,
              math.max(1, column - 2 * inset),
              h - (scrolling ? 4 : 16),
              prefs.paragraphGap,
              scaler,
            );
            _resetScrollPages();
            _scrollOrigin = _anchor;
            _lastSlot = 0;
            _pageHeight = h;
          }
          final first = _paginator!.at(_anchor);
          final second = _dual ? _paginator!.adjacent(first, 1) : null;
          final end = second?.end ?? first.end;
          if (_publishedEnd != end) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _publish(_anchor.clamp(first.start, end - 1), end);
            });
          }
          if (scrolling) {
            const center = ValueKey('txt-scroll-center');
            return Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _pointerDown,
              onPointerMove: _pointerMove,
              onPointerCancel: _pointerCancel,
              onPointerUp: (event) =>
                  _pointerUp(event, size.maxWidth, swipes: false),
              child: Center(
                child: SizedBox(
                  width: column,
                  child: CustomScrollView(
                    key: ValueKey(layout),
                    controller: _scroll,
                    center: center,
                    slivers: [
                      SliverFixedExtentList.builder(
                        itemExtent: h,
                        itemBuilder: (context, index) {
                          final page = _scrollPage(-index - 1);
                          return page == null
                              ? null
                              : _text(page, column, h, inset);
                        },
                      ),
                      SliverFixedExtentList.builder(
                        key: center,
                        itemExtent: h,
                        itemBuilder: (context, index) {
                          final page = _scrollPage(index);
                          return page == null
                              ? null
                              : _text(page, column, h, inset);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerSignal: (event) {
              if (event is PointerScrollEvent &&
                  event.scrollDelta.dy != 0 &&
                  DateTime.now().difference(_lastWheel).inMilliseconds > 235) {
                _lastWheel = DateTime.now();
                _turn(event.scrollDelta.dy > 0 ? 1 : -1);
              }
            },
            onPointerDown: _pointerDown,
            onPointerMove: _pointerMove,
            onPointerCancel: _pointerCancel,
            onPointerUp: (event) =>
                _pointerUp(event, size.maxWidth, swipes: true),
            child: Center(
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: prefs.motion == PageMotion.slide
                      ? const Duration(milliseconds: 210)
                      : Duration.zero,
                  transitionBuilder: (child, animation) => SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(.22 * _direction, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Row(
                    key: ValueKey(first.start),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _text(first, column, h, inset),
                      if (second != null) _text(second, column, h, inset),
                      if (_dual && second == null) SizedBox(width: column),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _SelectableTxtPage extends StatefulWidget {
  const _SelectableTxtPage({
    super.key,
    required this.span,
    required this.onSelection,
  });
  final TextSpan span;
  final void Function(SelectedContent?, int?) onSelection;

  @override
  State<_SelectableTxtPage> createState() => _SelectableTxtPageState();
}

class _SelectableTxtPageState extends State<_SelectableTxtPage> {
  final _notifier = SelectionListenerNotifier();

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SelectionArea(
    onSelectionChanged: (content) {
      final range = _notifier.registered ? _notifier.selection.range : null;
      final start = range == null
          ? null
          : math.min(range.startOffset, range.endOffset);
      widget.onSelection(content, start);
    },
    child: SelectionListener(
      selectionNotifier: _notifier,
      child: Align(
        alignment: Alignment.topLeft,
        child: Text.rich(widget.span, textDirection: TextDirection.ltr),
      ),
    ),
  );
}
