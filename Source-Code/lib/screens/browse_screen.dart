import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/demo_data_banner.dart';
import '../widgets/price_tag.dart';
import 'part_detail_screen.dart';

enum _PartMatchKind { exactPartNumber, partialPartNumber, textMatch }

String _displayPartNumber(PartListing listing) => listing.partNumber.trim().isNotEmpty
    ? listing.partNumber.trim()
    : switch (listing.id) {
        'lst-1' => 'HY-51712-C8000',
        'lst-2' => 'MS-35120-68P00',
        'lst-3' => 'RE-KXA00124',
        'lst-4' => 'YM-B97-25442',
        'lst-5' => 'HY-87610-Q6010',
        'lst-6' => 'RE-594722/A',
        _ => '',
      };

_PartMatchKind? _matchKindForQuery(PartListing listing, String rawQuery) {
  final q = rawQuery.trim();
  if (q.isEmpty) return null;

  final normQuery = normalizePartNumber(q);
  final displayNo = _displayPartNumber(listing);
  final normPartNo = normalizePartNumber(displayNo);

  if (normQuery.isNotEmpty && normPartNo.isNotEmpty) {
    if (normPartNo == normQuery) return _PartMatchKind.exactPartNumber;
    if (normPartNo.contains(normQuery)) return _PartMatchKind.partialPartNumber;
  }

  final lowerQ = q.toLowerCase();
  final haystack = [
    listing.title,
    categoryLabel(listing.category),
    listing.description,
    listing.approxArea,
    ...listing.compatibleModels,
  ].join(' ').toLowerCase();
  if (haystack.contains(lowerQ)) return _PartMatchKind.textMatch;
  return null;
}

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key, required this.controller});

  final MarketplaceController controller;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

enum _SortOption { relevance, priceLowHigh, priceHighLow }

class _BrowseScreenState extends State<BrowseScreen> {
  String? _selectedArea;
  final _manualAreaController = TextEditingController();
  PartCondition? _selectedCondition;
  int? _maxPriceInr;
  _SortOption _sortOption = _SortOption.relevance;

  @override
  void dispose() {
    _manualAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final activeVehicle = controller.activeVehicle;
    final areas = controller.allListings.map((l) => l.approxArea).toSet().toList()..sort();

    final query = controller.searchQuery.trim();
    final listings = controller.allListings.where((item) {
      if (controller.selectedVehicleType != null &&
          item.vehicleType != controller.selectedVehicleType) {
        return false;
      }
      if (controller.selectedCategory != null &&
          item.category != controller.selectedCategory) {
        return false;
      }
      if (controller.onlyFittingActiveVehicle && !item.fitsVehicle(activeVehicle)) {
        return false;
      }
      if (_selectedArea != null && item.approxArea != _selectedArea) {
        return false;
      }
      final manualArea = _manualAreaController.text.trim().toLowerCase();
      if (manualArea.isNotEmpty && !item.approxArea.toLowerCase().contains(manualArea)) {
        return false;
      }
      if (_selectedCondition != null && item.condition != _selectedCondition) {
        return false;
      }
      if (_maxPriceInr != null && item.priceInr > _maxPriceInr!) {
        return false;
      }
      if (query.isNotEmpty && _matchKindForQuery(item, query) == null) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        if (_sortOption == _SortOption.priceLowHigh) {
          return a.priceInr.compareTo(b.priceInr);
        }
        if (_sortOption == _SortOption.priceHighLow) {
          return b.priceInr.compareTo(a.priceInr);
        }
        if (query.isNotEmpty) {
          final ma = _matchKindForQuery(a, query)?.index ?? 99;
          final mb = _matchKindForQuery(b, query)?.index ?? 99;
          if (ma != mb) return ma.compareTo(mb);
        }
        return b.createdAt.compareTo(a.createdAt);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpareSwap'),
        actions: [
          if (controller.isDemoMode)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Chip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(
                  Icons.science_outlined,
                  size: 16,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                label: const Text('Demo Data'),
                backgroundColor: theme.colorScheme.secondaryContainer,
                side: BorderSide.none,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
        children: [
          const DemoDataBanner(),
          const SizedBox(height: AppSpacing.md),

          // Search by part name, part number, model, or zone
          TextField(
            onChanged: controller.setSearchQuery,
            decoration: const InputDecoration(
              hintText: 'Search part name, part number, or model...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Active vehicle selector
          if (controller.garage.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              initialValue: activeVehicle?.id,
              decoration: const InputDecoration(
                labelText: 'Active Vehicle (Fitment Check)',
                prefixIcon: Icon(Icons.directions_car_outlined),
              ),
              items: controller.garage
                  .map(
                    (v) => DropdownMenuItem(
                      value: v.id,
                      child: Text(v.displayName, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (id) {
                if (id != null) controller.selectActiveVehicle(id);
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // Vehicle type & fitment filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: controller.selectedVehicleType == null,
                  onSelected: (_) => controller.setVehicleType(null),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilterChip(
                  avatar: const Icon(Icons.directions_car_outlined, size: 18),
                  label: const Text('Car'),
                  selected: controller.selectedVehicleType == VehicleType.car,
                  onSelected: (_) => controller.setVehicleType(
                    controller.selectedVehicleType == VehicleType.car ? null : VehicleType.car,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilterChip(
                  avatar: const Icon(Icons.two_wheeler_outlined, size: 18),
                  label: const Text('Bike'),
                  selected: controller.selectedVehicleType == VehicleType.bike,
                  onSelected: (_) => controller.setVehicleType(
                    controller.selectedVehicleType == VehicleType.bike ? null : VehicleType.bike,
                  ),
                ),
                if (activeVehicle != null) ...[
                  const SizedBox(width: AppSpacing.sm),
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
          const SizedBox(height: AppSpacing.sm),

          // Nearby-area filters (approximate zone only)
          if (areas.isNotEmpty) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                  ChoiceChip(
                    label: const Text('Any Area'),
                    selected: _selectedArea == null,
                    onSelected: (_) => setState(() => _selectedArea = null),
                  ),
                  ...areas.map((area) => Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.sm),
                        child: ChoiceChip(
                          label: Text(area),
                          selected: _selectedArea == area,
                          onSelected: (_) => setState(
                            () => _selectedArea = _selectedArea == area ? null : area,
                          ),
                        ),
                      )),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],

          // Product categories
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: PartCategory.values.map((category) {
                final isSelected = controller.selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(categoryLabel(category)),
                    selected: isSelected,
                    onSelected: (_) => controller.setCategory(isSelected ? null : category),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Condition & max price filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Any Condition'),
                  selected: _selectedCondition == null,
                  onSelected: (_) => setState(() => _selectedCondition = null),
                ),
                ...PartCondition.values.map((c) => Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.sm),
                      child: ChoiceChip(
                        label: Text(conditionLabel(c)),
                        selected: _selectedCondition == c,
                        onSelected: (_) =>
                            setState(() => _selectedCondition = _selectedCondition == c ? null : c),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cap in <int?>[null, 2000, 3500, 5000])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(cap == null ? 'Any Price' : '≤ ₹$cap'),
                      selected: _maxPriceInr == cap,
                      onSelected: (_) => setState(() => _maxPriceInr = cap),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Manual area entry (no precise GPS permission required)
          TextField(
            controller: _manualAreaController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Manual Area Filter (optional — no GPS required)',
              hintText: 'e.g. Indiranagar, HSR Layout',
              prefixIcon: Icon(Icons.edit_location_alt_outlined),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Recently Listed Parts',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              DropdownButton<_SortOption>(
                value: _sortOption,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: _SortOption.relevance, child: Text('Sort: Relevance')),
                  DropdownMenuItem(value: _SortOption.priceLowHigh, child: Text('Price: Low → High')),
                  DropdownMenuItem(value: _SortOption.priceHighLow, child: Text('Price: High → Low')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _sortOption = v);
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          if (listings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 48, color: theme.colorScheme.outline),
                  const SizedBox(height: AppSpacing.md),
                  Text('No matching parts found', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Try clearing filters or switching your active vehicle.',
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
                  matchKind: _matchKindForQuery(item, query),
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
    this.matchKind,
  });

  final PartListing listing;
  final VehicleProfile? activeVehicle;
  final VoidCallback onTap;
  final _PartMatchKind? matchKind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fits = listing.fitsVehicle(activeVehicle);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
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
                        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                      ),
                      child: Icon(
                        listing.vehicleType == VehicleType.car
                            ? Icons.directions_car
                            : Icons.two_wheeler,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(listing.title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${categoryLabel(listing.category)} • ${conditionLabel(listing.condition)}',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                          ),
                        ],
                      ),
                    ),
                    PriceTag(amountInr: listing.priceInr),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (matchKind == _PartMatchKind.exactPartNumber)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.verified, size: 16, color: Colors.green),
                        label: const Text('Exact Part No. Match'),
                        side: BorderSide.none,
                        backgroundColor: Colors.green.withValues(alpha: 0.16),
                      )
                    else if (matchKind == _PartMatchKind.partialPartNumber)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.search, size: 16),
                        label: const Text('Partial Part No. Match'),
                        side: BorderSide.none,
                        backgroundColor: theme.colorScheme.tertiaryContainer,
                      ),
                    if (_displayPartNumber(listing).isNotEmpty)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text('PN: ${_displayPartNumber(listing)}'),
                        side: BorderSide.none,
                      ),
                    if (listing.availability != ListingAvailability.available)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          listing.availability == ListingAvailability.reserved ? 'Reserved' : 'Sold',
                        ),
                        side: BorderSide.none,
                        backgroundColor: theme.colorScheme.errorContainer,
                      ),
                    if (listing.isDemoData)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: const Text('Fictional Demo'),
                        side: BorderSide.none,
                        backgroundColor: theme.colorScheme.secondaryContainer,
                      ),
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
      ),
    );
  }
}
