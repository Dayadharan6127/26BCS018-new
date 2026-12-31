import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../utils/formatters.dart';
import 'part_detail_screen.dart';

class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key, required this.controller});

  final MarketplaceController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final listings = controller.filteredListings;
    final activeVehicle = controller.activeVehicle;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpareSwap'),
        actions: [
          if (controller.isDemoMode)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(Icons.science_outlined, size: 16, color: theme.colorScheme.onSecondaryContainer),
                label: const Text('Demo Data'),
                backgroundColor: theme.colorScheme.secondaryContainer,
                side: BorderSide.none,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Clearly labelled fictional demo data + privacy notice
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Fictional local demo data. Seller contacts & exact addresses stay hidden until a pickup is accepted.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Search bar
          TextField(
            onChanged: controller.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search brake pads, visor, Hyundai i20...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 12),

          // Vehicle type & fitment filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: controller.selectedVehicleType == null,
                  onSelected: (_) => controller.setVehicleType(null),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.directions_car_outlined, size: 18),
                  label: const Text('Car'),
                  selected: controller.selectedVehicleType == VehicleType.car,
                  onSelected: (_) => controller.setVehicleType(
                    controller.selectedVehicleType == VehicleType.car ? null : VehicleType.car,
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.two_wheeler_outlined, size: 18),
                  label: const Text('Bike'),
                  selected: controller.selectedVehicleType == VehicleType.bike,
                  onSelected: (_) => controller.setVehicleType(
                    controller.selectedVehicleType == VehicleType.bike ? null : VehicleType.bike,
                  ),
                ),
                if (activeVehicle != null) ...[
                  const SizedBox(width: 8),
                  FilterChip(
                    avatar: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text('Fits ${activeVehicle.model}'),
                    selected: controller.onlyFittingActiveVehicle,
                    onSelected: controller.toggleFitmentFilter,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Part category chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: PartCategory.values.map((category) {
                final isSelected = controller.selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(categoryLabel(category)),
                    selected: isSelected,
                    onSelected: (_) => controller.setCategory(isSelected ? null : category),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          if (listings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 48, color: theme.colorScheme.outline),
                  const SizedBox(height: 12),
                  Text('No matching parts found', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Try clearing filters or switching your active vehicle in Garage.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...listings.map((item) => _ListingCard(
                  listing: item,
                  activeVehicle: activeVehicle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PartDetailScreen(
                        listing: item,
                        controller: controller,
                      ),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.listing,
    required this.activeVehicle,
    required this.onTap,
  });

  final PartListing listing;
  final VehicleProfile? activeVehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fits = listing.fitsVehicle(activeVehicle);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      listing.vehicleType == VehicleType.car
                          ? Icons.directions_car
                          : Icons.two_wheeler,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.title,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${categoryLabel(listing.category)} • ${conditionLabel(listing.condition)}',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatInr(listing.priceInr),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (fits)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      avatar: const Icon(Icons.check_circle, size: 16, color: Colors.green),
                      label: Text('Fits ${activeVehicle!.model}'),
                      side: BorderSide.none,
                      backgroundColor: Colors.green.withValues(alpha: 0.12),
                    ),
                  if (listing.isMine)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: const Text('Your Listing'),
                      side: BorderSide.none,
                      backgroundColor: theme.colorScheme.tertiaryContainer,
                    ),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.location_on_outlined, size: 16),
                    label: Text('${listing.approxArea} (~${listing.approxDistanceKm.toStringAsFixed(1)} km)'),
                    side: BorderSide.none,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
