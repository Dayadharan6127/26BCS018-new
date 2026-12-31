import 'package:material_ui/material_ui.dart';

import 'providers/marketplace_controller.dart';
import 'screens/browse_screen.dart';
import 'screens/garage_screen.dart';
import 'screens/requests_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/sell_screen.dart';
import 'services/local_demo_repository.dart';
import 'services/marketplace_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/state_views.dart';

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
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _controller = MarketplaceController(widget.repository ?? LocalDemoRepository());
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() => _loadError = null);
    try {
      await _controller.loadAll();
    } catch (e) {
      if (mounted) setState(() => _loadError = e.toString());
    }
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
          SavedScreen(
            controller: _controller,
            onExplore: () => setState(() => _selectedIndex = 0),
          ),
          SellScreen(controller: _controller),
          RequestsScreen(controller: _controller),
          GarageScreen(controller: _controller),
        ];

        final pendingCount = _controller.pendingSellerRequestsCount;

        Widget body;
        if (_loadError != null) {
          body = ErrorStateView(message: _loadError!, onRetry: _loadInitial);
        } else if (_controller.isLoading) {
          body = const LoadingStateView();
        } else {
          body = Column(
            children: [
              if (_controller.isDemoMode) const OfflineBanner(),
              Expanded(
                child: IndexedStack(index: _selectedIndex, children: destinations),
              ),
            ],
          );
        }

        return MaterialApp(
          title: 'SpareSwap',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: Scaffold(
            body: SafeArea(child: body),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Explore',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.bookmark_border),
                  selectedIcon: Icon(Icons.bookmark),
                  label: 'Saved',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.add_box_outlined),
                  selectedIcon: Icon(Icons.add_box),
                  label: 'My Listings',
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
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
