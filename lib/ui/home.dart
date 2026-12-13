import 'package:material_ui/material_ui.dart';

import 'library.dart';
import 'settings.dart';
import 'statistics.dart';
import 'sync_page.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _viewsKey = GlobalKey();
  int _tab = 0;
  static const _tabs = [
    (Icons.auto_stories_outlined, Icons.auto_stories, '书库'),
    (Icons.bar_chart_outlined, Icons.bar_chart_rounded, '统计'),
    (Icons.sync_alt_outlined, Icons.sync_alt, '局域网'),
    (Icons.tune_outlined, Icons.tune, '设置'),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final desktop = size.maxWidth >= 720;
      final views = IndexedStack(
        key: _viewsKey,
        index: _tab,
        children: [
          LibraryPage(onSync: () => setState(() => _tab = 2)),
          const StatisticsPage(),
          const SyncPage(),
          const SettingsPage(),
        ],
      );
      if (desktop) {
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                NavigationRail(
                  minWidth: 92,
                  groupAlignment: -.65,
                  labelType: NavigationRailLabelType.all,
                  selectedIndex: _tab,
                  onDestinationSelected: (index) =>
                      setState(() => _tab = index),
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 33,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  destinations: [
                    for (final (icon, selected, label) in _tabs)
                      NavigationRailDestination(
                        icon: Icon(icon),
                        selectedIcon: Icon(selected),
                        label: Text(label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: views),
              ],
            ),
          ),
        );
      }
      return Scaffold(
        body: SafeArea(child: views),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: [
            for (final (icon, selected, label) in _tabs)
              NavigationDestination(
                icon: Icon(icon),
                selectedIcon: Icon(selected),
                label: label,
              ),
          ],
        ),
      );
    },
  );
}
