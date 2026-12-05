import 'package:material_ui/material_ui.dart';

import 'catalog_screen.dart';
import 'favorites_screen.dart';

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
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) {
        FocusScope.of(context).unfocus();
        setState(() => _index = index);
      },
      destinations: const [
        NavigationDestination(
          key: ValueKey('nav-catalog'),
          icon: Icon(Icons.movie_outlined),
          selectedIcon: Icon(Icons.movie),
          label: 'Каталог',
        ),
        NavigationDestination(
          key: ValueKey('nav-favorites'),
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Избранное',
        ),
      ],
    ),
  );
}
