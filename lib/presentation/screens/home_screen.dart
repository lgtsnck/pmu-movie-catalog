import 'package:material_ui/material_ui.dart';

import '../localization.dart';
import 'catalog_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';

/// Keeps the catalog state and scroll position when switching tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({this.isMock = false, super.key});

  final bool isMock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _index,
      children: [
        CatalogScreen(isMock: widget.isMock),
        const FavoritesScreen(),
        const SettingsScreen(),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) {
        FocusScope.of(context).unfocus();
        setState(() => _index = index);
      },
      destinations: [
        NavigationDestination(
          key: const ValueKey('nav-catalog'),
          icon: const Icon(Icons.movie_outlined),
          selectedIcon: const Icon(Icons.movie),
          label: context.l10n.catalog,
        ),
        NavigationDestination(
          key: const ValueKey('nav-favorites'),
          icon: const Icon(Icons.favorite_border),
          selectedIcon: const Icon(Icons.favorite),
          label: context.l10n.favorites,
        ),
        NavigationDestination(
          key: const ValueKey('nav-settings'),
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings),
          label: context.l10n.settings,
        ),
      ],
    ),
  );
}
