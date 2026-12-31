import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/price_tag.dart';
import '../widgets/state_views.dart';
import 'part_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.onExplore,
  });

  final MarketplaceController controller;
  final VoidCallback onExplore;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final Set<String> _compareIds = {};
  final _notesController = TextEditingController();
  final Map<String, bool> _checklist = {
    'Check for cracks, bends, or warping': false,
    'Verify mounting tabs, brackets, and bolt holes': false,
    'Inspect electrical connectors / pin alignment': false,
    'Confirm manufacturer part number matches listing': false,
    'Check for rust, corrosion, or oil/fluid leaks': false,
  };

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  List<String> _warningFlags(PartListing item) {
    final flags = <String>[];
    if (item.partNumber.trim().isEmpty) {
      flags.add('Part No. unspecified');
    }
    if (item.condition == PartCondition.fair) {
      flags.add('Wear / possible damage (Fair)');
    }
    if (item.description.toLowerCase().contains('defect') ||
        item.description.toLowerCase().contains('leak') ||
        item.description.toLowerCase().contains('scratch')) {
      flags.add('Defect noted by seller');
    }
    return flags;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;
    final activeVehicle = controller.activeVehicle;
    final matchingParts =
        controller.allListings.where((l) => l.fitsVehicle(activeVehicle)).toList();

    final compareItems =
        matchingParts.where((l) => _compareIds.contains(l.id)).take(2).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved & Buyer Tools')),
      body: matchingParts.isEmpty
          ? EmptyStateView(
              icon: Icons.bookmark_border,
              title: 'No saved parts yet',
              subtitle:
                  'Parts matching your active vehicle appear here for quick access.',
              actionLabel: 'Explore Parts',
              onAction: widget.onExplore,
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(
                  'Saved for ${activeVehicle?.displayName ?? 'Your Vehicle'}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Tap the compare icon on up to 2 listings to compare price and condition side by side.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                ...matchingParts.map((item) {
                  final flags = _warningFlags(item);
                  final isCompared = _compareIds.contains(item.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => PartDetailScreen(
                                          listing: item,
                                          controller: controller,
                                        ),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.title, style: theme.textTheme.titleMedium),
                                        Text(
                                          '${conditionLabel(item.condition)} • ${item.approxArea}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                PriceTag(amountInr: item.priceInr),
                                IconButton(
                                  icon: Icon(
                                    isCompared ? Icons.compare_arrows : Icons.compare_arrows_outlined,
                                    color: isCompared ? theme.colorScheme.primary : null,
                                  ),
                                  tooltip: 'Compare side by side',
                                  onPressed: () => setState(() {
                                    if (isCompared) {
                                      _compareIds.remove(item.id);
                                    } else if (_compareIds.length < 2) {
                                      _compareIds.add(item.id);
                                    }
                                  }),
                                ),
                              ],
                            ),
                            if (flags.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: flags
                                    .map((f) => Chip(
                                          visualDensity: VisualDensity.compact,
                                          avatar: Icon(
                                            Icons.warning_amber_rounded,
                                            size: 16,
                                            color: theme.colorScheme.error,
                                          ),
                                          label: Text(f),
                                          side: BorderSide.none,
                                          backgroundColor: theme.colorScheme.errorContainer,
                                        ))
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                if (compareItems.length == 2) ...[
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Side-by-Side Comparison', style: theme.textTheme.titleMedium),
                          const Divider(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: compareItems
                                .map((c) => Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 6),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              c.title,
                                              style: theme.textTheme.labelLarge,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            PriceTag(amountInr: c.priceInr),
                                            Text('Condition: ${conditionLabel(c.condition)}',
                                                style: theme.textTheme.bodySmall),
                                            Text('Area: ${c.approxArea}',
                                                style: theme.textTheme.bodySmall),
                                          ],
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.lg),
                Text('Compatibility Notes', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Confirm bolt spacing / connector pin before pickup...',
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),
                Text('Pre-Purchase Inspection Checklist', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Card(
                  child: Column(
                    children: _checklist.keys
                        .map((label) => CheckboxListTile(
                              dense: true,
                              title: Text(label),
                              value: _checklist[label] ?? false,
                              onChanged: (v) =>
                                  setState(() => _checklist[label] = v ?? false),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
    );
  }
}
