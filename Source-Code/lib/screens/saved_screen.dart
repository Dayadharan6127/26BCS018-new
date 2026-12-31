import 'package:material_ui/material_ui.dart';

import '../providers/marketplace_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/price_tag.dart';
import '../widgets/state_views.dart';
import 'part_detail_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.onExplore,
  });

  final MarketplaceController controller;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    // Demo saved items: show parts matching the user's active vehicle.
    final activeVehicle = controller.activeVehicle;
    final matchingParts = controller.allListings
        .where((l) => l.fitsVehicle(activeVehicle))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: matchingParts.isEmpty
          ? EmptyStateView(
              icon: Icons.bookmark_border,
              title: 'No saved parts yet',
              subtitle:
                  'Parts matching your active vehicle appear here for quick access.',
              actionLabel: 'Explore Parts',
              onAction: onExplore,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: matchingParts.length,
              itemBuilder: (context, index) {
                final item = matchingParts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.bookmark),
                      title: Text(item.title),
                      subtitle: Text('${item.approxArea} • Fits ${activeVehicle?.model ?? ''}'),
                      trailing: PriceTag(amountInr: item.priceInr),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PartDetailScreen(
                            listing: item,
                            controller: controller,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
