import 'package:material_ui/material_ui.dart';

import 'providers/marketplace_controller.dart';
import 'screens/browse_screen.dart';
import 'screens/garage_screen.dart';
import 'screens/requests_screen.dart';
import 'screens/sell_screen.dart';
import 'services/local_demo_repository.dart';
import 'services/marketplace_repository.dart';
import 'theme/app_theme.dart';

class SpareSwapApp extends StatefulWidget {
  const SpareSwapApp({super.key, this.repository});

  /// Inject a live backend implementation here when moving past local demo mode.
  final MarketplaceRepository? repository;

  @override
  State<SpareSwapApp> createState() => _SpareSwapAppState();
}

class _SpareSwapAppState extends State<SpareSwapApp> {
  late final MarketplaceController _controller;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = MarketplaceController(widget.repository ?? LocalDemoRepository());
    _controller.loadAll();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final destinations = <Widget>[
          BrowseScreen(controller: _controller),
          SellScreen(controller: _controller),
          RequestsScreen(controller: _controller),
          GarageScreen(controller: _controller),
        ];

        final pendingCount = _controller.pendingSellerRequestsCount;

        return MaterialApp(
          title: 'SpareSwap',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: Scaffold(
            body: _controller.isLoading
                ? const Center(child: CircularProgressIndicator())
                : IndexedStack(index: _selectedIndex, children: destinations),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search),
                  label: 'Browse',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.add_box_outlined),
                  selectedIcon: Icon(Icons.add_box),
                  label: 'Sell',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: pendingCount > 0,
                    label: Text('$pendingCount'),
                    child: const Icon(Icons.handshake_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: pendingCount > 0,
                    label: Text('$pendingCount'),
                    child: const Icon(Icons.handshake),
                  ),
                  label: 'Requests',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.garage_outlined),
                  selectedIcon: Icon(Icons.garage),
                  label: 'Garage',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
