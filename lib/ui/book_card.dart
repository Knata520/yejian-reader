import 'dart:io';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    required this.cover,
    this.coverRevision,
    this.progress,
    this.showStatus = true,
  });
  final Book book;
  final File cover;
  final ValueListenable<int>? coverRevision;
  final double? progress;
  final bool showStatus;

  static const _covers = [
    Color(0xff30564b),
    Color(0xff774a3f),
    Color(0xff425574),
    Color(0xff624a68),
    Color(0xff675732),
    Color(0xff49677b),
  ];

  @override
  Widget build(BuildContext context) {
    final ink =
        _covers[book.fileHash.codeUnits.fold(0, (a, b) => a + b) %
            _covers.length];
    final type = book.format.toUpperCase();
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(ink, Colors.white, .12)!,
            ink,
            Color.lerp(ink, Colors.black, .26)!,
          ],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, limits) {
          final room = limits.maxHeight > 88 && limits.maxWidth > 70;
          final inset = room ? 13.0 : 6.0;
          return Padding(
            padding: EdgeInsets.all(inset),
            child: Column(
              mainAxisAlignment: room
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  book.title,
                  maxLines: room ? 3 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: room ? 17 : 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (room && book.author.isNotEmpty)
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                if (room) ...[
                  const SizedBox(height: 10),
                  Text(
                    type,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      letterSpacing: 1.6,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
    Widget coverImage(int revision) => Image.file(
      cover,
      fit: BoxFit.cover,
      key: ValueKey((cover.path, book.updatedAt, revision)),
      errorBuilder: (_, _, _) => fallback,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (book.coverFileName == null)
            fallback
          else if (coverRevision case final revision?)
            ValueListenableBuilder(
              valueListenable: revision,
              builder: (context, value, child) => coverImage(value),
            )
          else
            coverImage(0),
          if (showStatus && book.finished)
            Positioned(
              top: 11,
              right: -22,
              child: Semantics(
                label: '已读完',
                child: Transform.rotate(
                  angle: .65,
                  child: Container(
                    color: const Color(0xff315a4d),
                    width: 96,
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    alignment: Alignment.center,
                    child: const Text(
                      '已读完',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (showStatus && !book.hasLocalFile)
            Positioned(
              top: 6,
              left: 6,
              child: Tooltip(
                message: '待拉取',
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(
                    Icons.cloud_download_outlined,
                    size: 17,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          if (showStatus && !book.finished && progress != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                semanticsLabel: '阅读进度',
                backgroundColor: Colors.black38,
                color: const Color(0xffb5d2a8),
              ),
            ),
        ],
      ),
    );
  }
}

class SeriesStack extends StatelessWidget {
  const SeriesStack({
    super.key,
    required this.name,
    required this.books,
    required this.coverFor,
    this.coverRevisionFor,
    required this.onOpen,
    required this.onMenu,
  });
  final String name;
  final List<Book> books;
  final File Function(Book) coverFor;
  final ValueListenable<int> Function(String)? coverRevisionFor;
  final VoidCallback onOpen;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final count = books.where((b) => b.finished).length;
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 12, 9, 12),
          child: Row(
            children: [
              SizedBox(
                width: 90,
                height: 84,
                child: Stack(
                  children: [
                    Positioned(
                      top: 6,
                      left: 24,
                      bottom: 6,
                      right: 5,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    if (books.length > 1)
                      Positioned(
                        top: 3,
                        left: 12,
                        bottom: 3,
                        width: 56,
                        child: BookCover(
                          book: books[1],
                          cover: coverFor(books[1]),
                          coverRevision: coverRevisionFor?.call(
                            books[1].fileHash,
                          ),
                          showStatus: false,
                        ),
                      ),
                    if (books.isNotEmpty)
                      Positioned(
                        top: 0,
                        left: 0,
                        bottom: 0,
                        width: 57,
                        child: BookCover(
                          book: books.first,
                          cover: coverFor(books.first),
                          coverRevision: coverRevisionFor?.call(
                            books.first.fileHash,
                          ),
                          showStatus: false,
                        ),
                      )
                    else
                      Positioned(
                        top: 0,
                        left: 0,
                        bottom: 0,
                        width: 57,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.collections_bookmark_outlined,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text('已读 $count/${books.length}'),
                  ],
                ),
              ),
              IconButton(
                tooltip: '管理系列',
                onPressed: onMenu,
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
