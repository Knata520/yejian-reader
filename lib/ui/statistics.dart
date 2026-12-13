import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../data/database.dart';

String _duration(int seconds) {
  final minutes = seconds ~/ 60;
  if (minutes >= 60) return '${minutes ~/ 60} 小时 ${minutes % 60} 分钟';
  if (minutes > 0) return '$minutes 分钟';
  return '$seconds 秒';
}

class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});
  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  late final _store = ref.read(servicesProvider).store;
  late final _sessions = _store.watchSessions();
  late final _books = _store.watchBooks();

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _sessions,
    builder: (context, sessions) => StreamBuilder(
      stream: _books,
      builder: (context, books) {
        final items = sessions.data ?? <ReadingSession>[];
        final visible = books.data ?? <Book>[];
        final day = DateUtils.dateOnly(DateTime.now());
        final days = List.generate(
          7,
          (i) => DateTime(day.year, day.month, day.day - 6 + i),
        );
        final week = DateTime(day.year, day.month, day.day - day.weekday + 1);
        final daily = List.filled(days.length, 0);
        final totals = <String, int>{};
        var all = 0;
        var thisWeek = 0;
        for (final session in items) {
          all += session.durationSec;
          totals.update(
            session.bookHash,
            (value) => value + session.durationSec,
            ifAbsent: () => session.durationSec,
          );
          var start = session.start.toLocal();
          final end = start.add(Duration(seconds: session.durationSec));
          while (start.isBefore(end)) {
            final midnight = DateTime(start.year, start.month, start.day + 1);
            final until = end.isBefore(midnight) ? end : midnight;
            final seconds = until.difference(start).inSeconds;
            if (!start.isBefore(week) &&
                !start.isAfter(DateTime(day.year, day.month, day.day + 1))) {
              thisWeek += seconds;
            }
            final index = days.indexWhere(
              (date) => DateUtils.isSameDay(date, start),
            );
            if (index >= 0) daily[index] += seconds;
            start = until;
          }
        }
        final ranking =
            visible.where((book) => totals.containsKey(book.fileHash)).toList()
              ..sort(
                (a, b) => totals[b.fileHash]!.compareTo(totals[a.fileHash]!),
              );
        final max = daily.fold(1, math.max);
        final theme = Theme.of(context);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
              children: [
                Text(
                  '阅读统计',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (label, value) in [
                      ('今日', _duration(daily.last)),
                      ('本周', _duration(thisWeek)),
                      ('累计', _duration(all)),
                      (
                        '已读完',
                        '${visible.where((book) => book.finished).length} 本',
                      ),
                    ])
                      SizedBox(
                        width: 153,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(label, style: theme.textTheme.labelLarge),
                                const SizedBox(height: 5),
                                Text(
                                  value,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('近七天', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 22, 10, 12),
                    child: Row(
                      children: [
                        for (var i = 0; i < days.length; i++)
                          Expanded(
                            child: Column(
                              children: [
                                Tooltip(
                                  message: _duration(daily[i]),
                                  child: SizedBox(
                                    height: 118,
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(5),
                                              ),
                                          color: i == 6
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.tertiary,
                                        ),
                                        child: SizedBox(
                                          width: 22,
                                          height: math.max(
                                            2,
                                            118 * daily[i] / max,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${days[i].month}/${days[i].day}',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text('单书阅读时长', style: theme.textTheme.titleLarge),
                if (ranking.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Text('还没有阅读记录'),
                  ),
                for (final book in ranking)
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text(book.title),
                    trailing: Text(_duration(totals[book.fileHash]!)),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
