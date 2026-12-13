import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app.dart';
import '../data/database.dart';
import '../services/covers.dart';
import '../services/lan_sync.dart';
import 'book_card.dart';
import 'sync_page.dart' show PullProgressIndicator;

enum _Shelf { all, series, ungrouped, finished }

enum _Sort { recent, added, title, author }

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key, required this.onSync});
  final VoidCallback onSync;
  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  late final _app = ref.read(servicesProvider);
  late final _books = _app.store.watchBooks();
  late final _series = _app.store.watchSeries();
  late final _progress = _app.store.watchProgress();
  final _selection = <String>{};
  final _search = TextEditingController();
  _Shelf _shelf = _Shelf.all;
  _Sort _sort = _Sort.recent;
  String _query = '';
  String? _seriesId;
  bool _busy = false;
  PullProgress? _pullProgress;
  bool _dragging = false;
  bool _selecting = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _notice(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await work();
    } on Object catch (error) {
      _notice(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _pullProgress = null;
        });
      }
    }
  }

  Future<void> _import(List<String> paths) => _run(() async {
    var count = 0;
    final errors = <String>[];
    for (final path in paths) {
      try {
        await _app.importer.add(path);
        count++;
      } on Object catch (error) {
        errors.add('${File(path).uri.pathSegments.last} · $error');
      }
    }
    _notice(
      [
        if (count > 0) '已处理 $count 本书',
        if (errors.isNotEmpty)
          '失败 ${errors.length} 本\n${errors.take(3).join('\n')}',
      ].join('\n'),
    );
  });

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['epub', 'txt', 'pdf'],
    );
    if (result != null) {
      await _import(result.paths.whereType<String>().toList());
    }
  }

  Future<void> _open(Book book) async {
    if (_selecting) {
      setState(() {
        if (!_selection.add(book.fileHash)) _selection.remove(book.fileHash);
      });
      return;
    }
    if (book.hasLocalFile &&
        await _app.storage.bookFile(book.fileHash, book.format).exists()) {
      if (mounted) await context.push('/read/${book.fileHash}');
      return;
    }
    if (!mounted) return;
    final pull = _app.client.canPull(book.fileHash);
    final answer = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('书籍待拉取'),
        content: Text('「${book.title}」的本体文件可从局域网设备拉取，也可重新导入原文件。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'import'),
            child: const Text('重新导入'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'sync'),
            child: Text(pull ? '拉取本体' : '连接设备'),
          ),
        ],
      ),
    );
    if (!mounted || answer == null) return;
    if (answer == 'import') {
      await _pick();
    } else if (pull) {
      await _run(() async {
        await _app.client.pull(
          book.fileHash,
          onProgress: (progress) {
            if (mounted) setState(() => _pullProgress = progress);
          },
        );
        if (mounted) {
          setState(() => _pullProgress = null);
          await context.push('/read/${book.fileHash}');
        }
      });
    } else {
      widget.onSync();
    }
  }

  Future<void> _bookMenu(Book book, List<BookSeries> series) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(book.title),
              subtitle: Text(
                book.author.isEmpty ? book.format.toUpperCase() : book.author,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.collections_bookmark_outlined),
              title: const Text('加入系列 / 编辑卷序号'),
              onTap: () => Navigator.pop(context, 'series'),
            ),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: const Text('更换封面'),
              onTap: () => Navigator.pop(context, 'cover'),
            ),
            ListTile(
              leading: const Icon(Icons.task_alt),
              title: Text(book.finished ? '标为未读完' : '标为已读完'),
              onTap: () => Navigator.pop(context, 'finished'),
            ),
            if (book.hasLocalFile)
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: const Text('仅清理本机文件'),
                subtitle: const Text('释放空间，保留进度和书库记录'),
                onTap: () => Navigator.pop(context, 'clear'),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('从书库彻底移除'),
              subtitle: const Text('移除状态将同步到局域网设备'),
              onTap: () => Navigator.pop(context, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'series':
        await _assign(series, [book.fileHash], book: book);
      case 'cover':
        await _changeCover(book);
      case 'finished':
        await _run(() => _app.store.setFinished(book.fileHash, !book.finished));
      case 'clear':
        await _run(() => _app.storage.clearBook(book, remove: false));
      case 'remove':
        if (await _confirm('从书库彻底移除', '确定移除「${book.title}」吗？重新导入同一文件可恢复记录。')) {
          await _run(() => _app.storage.clearBook(book, remove: true));
        }
    }
  }

  Future<bool> _confirm(String title, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('移除'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _changeCover(Book book) async {
    final option = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('更换封面'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.travel_explore),
              title: const Text('搜索在线封面'),
              subtitle: const Text('Open Library / Google Books'),
              onTap: () => Navigator.pop(context, 'online'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('选择本地图片'),
              onTap: () => Navigator.pop(context, 'local'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || option == null) return;
    if (option == 'local') {
      final selected = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );
      final path = selected?.files.first.path;
      if (path != null) {
        await _run(() async {
          final file = File(path);
          if (await file.length() > 24 * 1024 * 1024) {
            throw const FormatException('封面文件过大');
          }
          await _app.importer.replaceCover(
            book,
            await Covers.thumbnail(await file.readAsBytes()),
          );
          await FileImage(_app.storage.coverFile(book.fileHash)).evict();
        });
      }
    } else {
      final pending = _app.covers.search(book.title, book.author);
      final cover = await showDialog<CoverCandidate>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('选择在线封面'),
          content: SizedBox(
            width: 580,
            height: 390,
            child: FutureBuilder<List<CoverCandidate>>(
              future: pending,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.isEmpty) {
                  return const Center(child: Text('没有匹配的封面'));
                }
                return LayoutBuilder(
                  builder: (context, size) => GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: size.maxWidth > 425 ? 4 : 2,
                      childAspectRatio: .64,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final item = snapshot.data![index];
                      return InkWell(
                        onTap: () => Navigator.pop(context, item),
                        child: Column(
                          children: [
                            Expanded(
                              child: Image.network(
                                item.url.toString(),
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.broken_image_outlined),
                              ),
                            ),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item.source,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('关闭'),
            ),
          ],
        ),
      );
      if (cover != null) {
        await _run(() async {
          await _app.importer.replaceCover(
            book,
            await _app.covers.download(cover),
          );
          await FileImage(_app.storage.coverFile(book.fileHash)).evict();
        });
      }
    }
  }

  Future<void> _editSeries([BookSeries? current]) async {
    var name = current?.name ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(current == null ? '新建系列' : '重命名系列'),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: '系列名称'),
          onChanged: (text) => name = text,
          onFieldSubmitted: (_) => Navigator.pop(context, name.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, name.trim()),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await _run(() => _app.store.saveSeries(result, id: current?.uuid));
    }
  }

  Future<void> _manageSeries(BookSeries series) async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(series.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'delete'),
            child: const Text('移除系列'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'rename'),
            child: const Text('重命名'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (action == 'rename') await _editSeries(series);
    if (action == 'delete' && await _confirm('移除系列', '系列中的书籍将移到未分组。')) {
      await _run(() => _app.store.deleteSeries(series.uuid));
      if (mounted) setState(() => _seriesId = null);
    }
  }

  Future<void> _assign(
    List<BookSeries> series,
    List<String> hashes, {
    Book? book,
  }) async {
    var selected = book?.seriesUuid ?? '';
    var index = book?.seriesIndex?.toString() ?? '';
    final decision = await showDialog<(String?, double?)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(book == null ? '为 ${hashes.length} 本书分组' : '编辑所属系列'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: series.any((s) => s.uuid == selected) ? selected : '',
                isExpanded: true,
                onChanged: (value) => refresh(() => selected = value ?? ''),
                items: [
                  const DropdownMenuItem(value: '', child: Text('未分组')),
                  for (final row in series)
                    DropdownMenuItem(value: row.uuid, child: Text(row.name)),
                ],
              ),
              if (selected.isNotEmpty && book != null)
                TextFormField(
                  initialValue: index,
                  onChanged: (value) => index = value,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: '卷序号'),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                final volume = double.tryParse(index);
                if (selected.isNotEmpty &&
                    index.trim().isNotEmpty &&
                    (volume == null || !volume.isFinite)) {
                  return;
                }
                Navigator.pop(context, (
                  selected.isEmpty ? null : selected,
                  selected.isEmpty ? null : volume,
                ));
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (decision == null) return;
    await _run(
      () => _app.store.assignSeries(hashes, decision.$1, index: decision.$2),
    );
    if (mounted) {
      setState(() {
        _selecting = false;
        _selection.clear();
      });
    }
  }

  bool _matchesBook(Book book, String query) =>
      '${book.title} ${book.author}'.toLowerCase().contains(query);

  List<Book> _filtered(List<Book> books, String query) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    final list = books
        .where(
          (book) =>
              _matchesBook(book, query) &&
              switch (_shelf) {
                _Shelf.all => true,
                _Shelf.series => _seriesId == book.seriesUuid,
                _Shelf.ungrouped => book.seriesUuid == null,
                _Shelf.finished => book.finished,
              },
        )
        .toList();
    return list..sort((a, b) {
      if (_shelf == _Shelf.series && _seriesId != null) {
        final volume = (a.seriesIndex ?? double.infinity).compareTo(
          b.seriesIndex ?? double.infinity,
        );
        if (volume != 0) return volume;
      }
      final result = switch (_sort) {
        _Sort.recent => (b.lastOpenedAt ?? epoch).compareTo(
          a.lastOpenedAt ?? epoch,
        ),
        _Sort.added => b.addedAt.compareTo(a.addedAt),
        _Sort.title => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        _Sort.author => a.author.toLowerCase().compareTo(
          b.author.toLowerCase(),
        ),
      };
      return result == 0 ? a.title.compareTo(b.title) : result;
    });
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _books,
    builder: (context, books) => StreamBuilder(
      stream: _series,
      builder: (context, series) => StreamBuilder(
        stream: _progress,
        builder: (context, progress) {
          final all = books.data ?? [];
          final groups = series.data ?? [];
          final locations = {
            for (final row in progress.data ?? <ReadingProgress>[])
              row.bookHash: row.percent,
          };
          final grid = _app.preferences.flag('grid', true);
          final grouped = _shelf == _Shelf.series && _seriesId == null;
          final query = _query.toLowerCase().trim();
          final visible = grouped ? const <Book>[] : _filtered(all, query);
          final booksBySeries = <String, List<Book>>{};
          if (grouped) {
            for (final book in all) {
              if (book.seriesUuid case final id?) {
                (booksBySeries[id] ??= []).add(book);
              }
            }
          }
          final visibleGroups = grouped
              ? groups.where((group) {
                  return group.name.toLowerCase().contains(query) ||
                      (booksBySeries[group.uuid]?.any(
                            (book) => _matchesBook(book, query),
                          ) ??
                          false);
                }).toList()
              : const <BookSeries>[];
          final colors = Theme.of(context).colorScheme;
          final page = CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '书库',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: _busy ? null : _pick,
                            icon: const Icon(Icons.add),
                            label: const Text('添加书籍'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final (shelf, label) in const [
                            (_Shelf.all, '全部'),
                            (_Shelf.series, '系列'),
                            (_Shelf.ungrouped, '未分组'),
                            (_Shelf.finished, '已读完'),
                          ])
                            ChoiceChip(
                              label: Text(label),
                              selected: shelf == _shelf,
                              showCheckmark: false,
                              onSelected: (_) => setState(() {
                                _shelf = shelf;
                                _seriesId = null;
                                _selection.clear();
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          if (_seriesId != null)
                            IconButton(
                              tooltip: '返回系列',
                              onPressed: () => setState(() => _seriesId = null),
                              icon: const Icon(Icons.arrow_back),
                            ),
                          Expanded(
                            child: TextField(
                              controller: _search,
                              onChanged: (value) =>
                                  setState(() => _query = value),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.search),
                                hintText: '搜索书名或作者',
                                isDense: true,
                              ),
                            ),
                          ),
                          if (grouped)
                            IconButton(
                              tooltip: '新建系列',
                              onPressed: _editSeries,
                              icon: const Icon(
                                Icons.create_new_folder_outlined,
                              ),
                            )
                          else ...[
                            PopupMenuButton<_Sort>(
                              tooltip: '排序',
                              initialValue: _sort,
                              icon: const Icon(Icons.sort),
                              onSelected: (value) =>
                                  setState(() => _sort = value),
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: _Sort.recent,
                                  child: Text('最近阅读'),
                                ),
                                PopupMenuItem(
                                  value: _Sort.added,
                                  child: Text('添加时间'),
                                ),
                                PopupMenuItem(
                                  value: _Sort.title,
                                  child: Text('书名'),
                                ),
                                PopupMenuItem(
                                  value: _Sort.author,
                                  child: Text('作者'),
                                ),
                              ],
                            ),
                            IconButton(
                              tooltip: grid ? '切换列表' : '切换封面墙',
                              onPressed: () =>
                                  _app.preferences.setFlag('grid', !grid),
                              icon: Icon(
                                grid
                                    ? Icons.view_list_outlined
                                    : Icons.grid_view_outlined,
                              ),
                            ),
                            IconButton(
                              tooltip: '批量选择',
                              isSelected: _selecting,
                              icon: Icon(
                                _selecting ? Icons.close : Icons.checklist,
                              ),
                              onPressed: () => setState(() {
                                _selecting = !_selecting;
                                _selection.clear();
                              }),
                            ),
                          ],
                        ],
                      ),
                      if (_selecting && !grouped)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Text('已选 ${_selection.length} 本'),
                              const SizedBox(width: 12),
                              OutlinedButton(
                                onPressed: _selection.isEmpty
                                    ? null
                                    : () =>
                                          _assign(groups, _selection.toList()),
                                child: const Text('批量加入系列'),
                              ),
                            ],
                          ),
                        ),
                      if (_busy)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: switch (_pullProgress) {
                            final progress? => PullProgressIndicator(
                              progress: progress,
                            ),
                            null => const LinearProgressIndicator(),
                          },
                        ),
                    ],
                  ),
                ),
              ),
              if (books.hasError || series.hasError || progress.hasError)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      '无法载入书架\n${books.error ?? series.error ?? progress.error}',
                    ),
                  ),
                )
              else if (!books.hasData || (grouped && !series.hasData))
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (grouped && visibleGroups.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 360,
                          mainAxisExtent: 117,
                          mainAxisSpacing: 7,
                          crossAxisSpacing: 7,
                        ),
                    itemCount: visibleGroups.length,
                    itemBuilder: (context, i) {
                      final current = visibleGroups[i];
                      final inSeries = (booksBySeries[current.uuid] ?? <Book>[])
                        ..sort(
                          (a, b) => (a.seriesIndex ?? double.infinity)
                              .compareTo(b.seriesIndex ?? double.infinity),
                        );
                      return SeriesStack(
                        name: current.name,
                        books: inSeries,
                        coverFor: (book) =>
                            _app.storage.coverFile(book.fileHash),
                        coverRevisionFor: _app.storage.coverRevision,
                        onOpen: () => setState(() {
                          _seriesId = current.uuid;
                          _query = '';
                          _search.clear();
                        }),
                        onMenu: () => _manageSeries(current),
                      );
                    },
                  ),
                )
              else if (visible.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
                  sliver: grid
                      ? SliverGrid.builder(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 173,
                                childAspectRatio: .59,
                                mainAxisSpacing: 15,
                                crossAxisSpacing: 13,
                              ),
                          itemCount: visible.length,
                          itemBuilder: (context, index) =>
                              _card(visible[index], groups, locations, true),
                        )
                      : SliverList.builder(
                          itemCount: visible.length,
                          itemBuilder: (context, index) =>
                              _card(visible[index], groups, locations, false),
                        ),
                )
              else
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 55),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Icon(
                                grouped
                                    ? Icons.collections_bookmark_outlined
                                    : Icons.auto_stories_outlined,
                                size: 38,
                                color: colors.onSecondaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            grouped
                                ? groups.isEmpty
                                      ? '暂无系列'
                                      : '没有符合条件的系列'
                                : all.isEmpty
                                ? '书架还是空的'
                                : '没有符合条件的书籍',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (all.isEmpty && !grouped)
                            Padding(
                              padding: const EdgeInsets.only(top: 7),
                              child: Text(
                                Platform.isWindows
                                    ? '添加或拖入 EPUB、TXT、PDF 文件'
                                    : '添加 EPUB、TXT、PDF 文件',
                              ),
                            ),
                          if (grouped)
                            TextButton(
                              onPressed: _editSeries,
                              child: const Text('新建系列'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
          if (!Platform.isWindows) return page;
          return DropTarget(
            onDragEntered: (_) => setState(() => _dragging = true),
            onDragExited: (_) => setState(() => _dragging = false),
            onDragDone: (details) {
              setState(() => _dragging = false);
              _import(details.files.map((file) => file.path).toList());
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                page,
                if (_dragging)
                  IgnorePointer(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: .89),
                        border: Border.all(color: colors.primary, width: 3),
                      ),
                      child: const Text('松开以添加书籍'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _card(
    Book book,
    List<BookSeries> groups,
    Map<String, double> progress,
    bool grid,
  ) {
    final theme = Theme.of(context);
    final selected = _selection.contains(book.fileHash);
    final cover = BookCover(
      book: book,
      cover: _app.storage.coverFile(book.fileHash),
      coverRevision: _app.storage.coverRevision(book.fileHash),
      progress: progress[book.fileHash],
    );
    final menu = IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: '管理 ${book.title}',
      onPressed: () => _bookMenu(book, groups),
      icon: const Icon(Icons.more_vert, size: 18),
    );
    final byline = [
      if (book.seriesIndex != null)
        '第 ${book.seriesIndex!.toString().replaceFirst(RegExp(r'\.0$'), '')} 卷',
      if (book.author.isNotEmpty) book.author,
      if (book.author.isEmpty) book.format.toUpperCase(),
    ].join(' · ');
    return GestureDetector(
      onSecondaryTap: () => _bookMenu(book, groups),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: _busy ? null : () => _open(book),
        onLongPress: () => _bookMenu(book, groups),
        child: Opacity(
          opacity: _selecting && !selected ? .72 : 1,
          child: grid
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          cover,
                          if (_selecting)
                            Positioned(
                              right: 4,
                              bottom: 5,
                              child: Icon(
                                selected
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 3),
                            child: Text(
                              book.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                        ),
                        if (!_selecting)
                          SizedBox(width: 31, height: 31, child: menu),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 3),
                      child: Text(
                        byline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  ],
                )
              : ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 5,
                  ),
                  leading: SizedBox(width: 38, height: 55, child: cover),
                  title: Text(book.title),
                  subtitle: Text(byline),
                  trailing: _selecting
                      ? Icon(
                          selected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                        )
                      : menu,
                ),
        ),
      ),
    );
  }
}
