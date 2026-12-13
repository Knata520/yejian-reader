import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../core/preferences.dart';
import 'reader_engine.dart';

class PdfReader extends StatefulWidget {
  const PdfReader({
    super.key,
    required this.path,
    required this.initial,
    required this.preferences,
    required this.commands,
    required this.onLocation,
    required this.onContents,
    required this.onSelection,
    required this.onActivity,
  });
  final String path;
  final String initial;
  final Preferences preferences;
  final ReaderCommands commands;
  final ValueChanged<ReaderLocation> onLocation;
  final ValueChanged<List<ContentsEntry>> onContents;
  final ValueChanged<ReaderSelection?> onSelection;
  final VoidCallback onActivity;

  @override
  State<PdfReader> createState() => _PdfReaderState();
}

class _PdfReaderState extends State<PdfReader> {
  final _controller = PdfViewerController();
  int _count = 0;
  int _selectionRevision = 0;
  bool _hasSelection = false;
  late final int _initialPage = _number(widget.initial);
  static int _number(String locator) =>
      math.max(1, int.tryParse(locator.split(':').last) ?? 1);

  @override
  void initState() {
    super.initState();
    widget.commands.turn = (direction) async {
      if (!_controller.isReady) return;
      final visible = _controller.currentPageRange;
      final page = _controller.pageNumber ?? 1;
      await _go(
        direction > 0
            ? (visible?.lastPageNumber ?? page) + 1
            : (visible?.firstPageNumber ?? page) - 1,
      );
    };
    widget.commands.jump = (locator) => _go(_number(locator));
  }

  Future<void> _go(int page) async {
    if (!_controller.isReady || _count == 0 || page < 1 || page > _count) {
      return;
    }
    await _controller.goToPage(
      pageNumber: page,
      duration: widget.preferences.motion == PageMotion.instant
          ? Duration.zero
          : const Duration(milliseconds: 235),
    );
  }

  @override
  void dispose() {
    widget.commands.turn = null;
    widget.commands.jump = null;
    super.dispose();
  }

  void _page(int? page) {
    if (!mounted || page == null || _count == 0) return;
    final last = _controller.currentPageRange?.lastPageNumber ?? page;
    widget.onLocation(
      ReaderLocation('page:$page', (last / _count).clamp(0.0, 1.0)),
    );
  }

  Future<void> _contents(PdfDocument document) async {
    _count = document.pages.length;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _page(_controller.pageNumber ?? _initialPage),
    );
    final nodes = await document.loadOutline();
    if (!mounted) return;
    List<ContentsEntry> flatten(List<PdfOutlineNode> list, int depth) => [
      for (final node in list) ...[
        if (node.dest case final dest?)
          ContentsEntry(node.title, 'page:${dest.pageNumber}', depth),
        ...flatten(node.children, depth + 1),
      ],
    ];
    widget.onContents(flatten(nodes, 0));
  }

  Future<void> _select(PdfTextSelection selection) async {
    final request = ++_selectionRevision;
    final range = selection.textSelectionPointRange;
    _hasSelection = range != null;
    if (range == null || !selection.isCopyAllowed) {
      widget.onSelection(null);
      return;
    }
    final text = (await selection.getSelectedText()).trim();
    if (!mounted || request != _selectionRevision) return;
    if (text.isEmpty) {
      widget.onSelection(null);
      return;
    }
    final start = range.start;
    final full = start.text.fullText;
    final end = range.end.text.pageNumber == start.text.pageNumber
        ? range.end.index + 1
        : start.index + text.length;
    final context = full.substring(
      (start.index - 160).clamp(0, full.length),
      (end + 160).clamp(0, full.length),
    );
    widget.onSelection(
      ReaderSelection(text, context, 'page:${start.text.pageNumber}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = widget.preferences;
    final scrolling = prefs.motion == PageMotion.scroll;
    final axis = scrolling ? Axis.vertical : Axis.horizontal;
    final background = Theme.of(context).colorScheme.surfaceContainer;
    return LayoutBuilder(
      builder: (context, size) {
        final dual =
            Platform.isWindows && prefs.dualPage && size.maxWidth >= 900;
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: dual ? 1440 : 850),
            child: PdfViewer.file(
              widget.path,
              controller: _controller,
              initialPageNumber: _initialPage,
              params: PdfViewerParams(
                backgroundColor: background,
                enableKeyboardNavigation: false,
                darkMode:
                    prefs.palette == ReaderPalette.ink &&
                    prefs.flag('pdfFilter', true),
                excludeImages: true,
                paging: scrolling
                    ? null
                    : PdfPaging(
                        duration: prefs.motion == PageMotion.instant
                            ? Duration.zero
                            : const Duration(milliseconds: 235),
                      ),
                layoutStrategy: dual && !scrolling
                    ? _HorizontalSpreads(prefs.margin)
                    : dual
                    ? FacingPagesLayout(
                        fitMode: PdfFitMode.fit,
                        margin: prefs.margin,
                      )
                    : SequentialPagesLayout(
                        scrollDirection: axis,
                        fitMode: scrolling ? PdfFitMode.fill : PdfFitMode.fit,
                        margin: prefs.margin,
                      ),
                pageAnchor: PdfPageAnchor.center,
                onPageChanged: _page,
                onGeneralTap: (context, controller, details) {
                  widget.onActivity();
                  if (!Platform.isAndroid ||
                      _hasSelection ||
                      details.type != PdfViewerGeneralTapType.tap) {
                    return false;
                  }
                  final width = controller.viewSize.width;
                  final x = details.localPosition.dx;
                  if (x < width * .16 || x > width * .84) {
                    widget.commands.turn?.call(x < width * .16 ? -1 : 1);
                    return true;
                  }
                  widget.commands.onTapCenter?.call();
                  return true;
                },
                onViewerReady: (document, controller) =>
                    unawaited(_contents(document)),
                textSelectionParams: PdfTextSelectionParams(
                  enabled: true,
                  onTextSelectionChange: (value) => unawaited(_select(value)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Keeps the two facing pages together as they slide horizontally.
class _HorizontalSpreads extends PdfPageLayoutStrategy {
  const _HorizontalSpreads(this.margin);
  final double margin;

  @override
  PdfPageLayout resolve(PdfPageLayoutContext context) {
    final vertical = FacingPagesLayout(
      fitMode: PdfFitMode.fit,
      margin: margin,
      singlePagesFillAvailableWidth: true,
    ).resolve(context);
    final spreadWidth = vertical.documentSize.width;
    final height = context.viewport.height;
    final rects = List<Rect>.filled(vertical.pageLayouts.length, Rect.zero);
    for (var i = 0; i < vertical.spreads.length; i++) {
      final spread = vertical.spreads[i];
      final pages = spread.pageNumbers.map((n) => vertical.pageLayouts[n - 1]);
      final top = pages.fold(double.infinity, (y, r) => math.min(y, r.top));
      final bottom = pages.fold(0.0, (y, r) => math.max(y, r.bottom));
      final offset = Offset(i * spreadWidth, (height - top - bottom) / 2);
      for (final page in spread.pageNumbers) {
        rects[page - 1] = vertical.pageLayouts[page - 1].shift(offset);
      }
    }
    return PdfPageLayout(
      pageLayouts: rects,
      documentSize: Size(spreadWidth * vertical.spreads.length, height),
      margin: margin,
      primaryAxis: Axis.horizontal,
      fitMode: PdfFitMode.fit,
      spreads: vertical.spreads,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _HorizontalSpreads && other.margin == margin;
  @override
  int get hashCode => margin.hashCode;
}
