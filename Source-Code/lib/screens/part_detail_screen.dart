import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/price_tag.dart';

class PartDetailScreen extends StatelessWidget {
  const PartDetailScreen({
    super.key,
    required this.listing,
    required this.controller,
  });

  final PartListing listing;
  final MarketplaceController controller;

  String get _demoPartNumber => listing.partNumber.trim().isNotEmpty
      ? listing.partNumber.trim()
      : switch (listing.id) {
        'lst-1' => 'HY-51712-C8000',
        'lst-2' => 'MS-35120-68P00',
        'lst-3' => 'RE-KXA00124',
        'lst-4' => 'YM-B97-25442',
        'lst-5' => 'HY-87610-Q6010',
        'lst-6' => 'RE-594722/A',
        _ => 'SS-DECLARED-${listing.id.split('-').last}',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeVehicle = controller.activeVehicle;
    final fits = listing.fitsVehicle(activeVehicle);

    return Scaffold(
      appBar: AppBar(title: const Text('Part Details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 100),
        children: [
          // Photo gallery placeholder (offline demo mode)
          SizedBox(
            height: 180,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _DemoPhotoTile(
                  label: 'Front View (Demo)',
                  icon: listing.vehicleType == VehicleType.car
                      ? Icons.directions_car
                      : Icons.two_wheeler,
                ),
                const SizedBox(width: AppSpacing.md),
                const _DemoPhotoTile(
                  label: 'Mount / Connector (Demo)',
                  icon: Icons.build_outlined,
                ),
                const SizedBox(width: AppSpacing.md),
                const _DemoPhotoTile(
                  label: 'Condition Close-up (Demo)',
                  icon: Icons.photo_camera_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Chip(
                label: Text(listing.vehicleType == VehicleType.car ? 'Car Part' : 'Bike Part'),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                label: Text('Condition: ${conditionLabel(listing.condition)}'),
                visualDensity: VisualDensity.compact,
              ),
              if (listing.isDemoData)
                Chip(
                  label: const Text('Fictional Demo'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  side: BorderSide.none,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(listing.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          PriceTag(amountInr: listing.priceInr, large: true),
          const SizedBox(height: AppSpacing.md),
          Text(listing.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.lg),

          // Seller-declared vs. independently verified distinction
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Specification & Verification Status', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  _VerificationRow(
                    label: 'Manufacturer Part No.',
                    value: _demoPartNumber,
                    status: 'Seller-declared',
                    verified: false,
                  ),
                  const Divider(height: 16),
                  _VerificationRow(
                    label: 'Part Condition',
                    value: conditionLabel(listing.condition),
                    status: 'Seller-declared',
                    verified: false,
                  ),
                  const Divider(height: 16),
                  _VerificationRow(
                    label: 'Fitment Match',
                    value: fits ? 'Matches ${activeVehicle!.displayName}' : 'Check list below',
                    status: 'Catalog-matched (not bench-verified)',
                    verified: fits,
                  ),
                  const Divider(height: 16),
                  _VerificationRow(
                    label: 'Seller Alias & Rating',
                    value: '${listing.sellerAlias} • ★ ${listing.sellerRating}',
                    status: 'Verified demo profile',
                    verified: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Compatible vehicle models
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        fits ? Icons.verified : Icons.build_circle_outlined,
                        color: fits ? Colors.green : theme.colorScheme.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          fits
                              ? 'Compatible with your ${activeVehicle!.displayName}'
                              : 'Compatible Vehicle Models',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: listing.compatibleModels
                        .map((m) => Chip(label: Text(m), visualDensity: VisualDensity.compact))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Privacy-protected seller & approximate pickup area card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(child: Icon(Icons.person_outline)),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(listing.sellerAlias, style: theme.textTheme.titleMedium),
                            Text(
                              '${listing.approxArea} (~${listing.approxDistanceKm.toStringAsFixed(1)} km) • ★ ${listing.sellerRating}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Icon(Icons.lock_outline, size: 16, color: theme.colorScheme.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Privacy protection: phone number, email, and street address are hidden. A safe public pickup zone and relay code unlock after acceptance.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: listing.isMine
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: FilledButton.icon(
                  onPressed: () => _openPickupSheet(context),
                  icon: const Icon(Icons.handshake_outlined),
                  label: const Text('Request Safe Pickup'),
                ),
              ),
            ),
    );
  }

  void _openPickupSheet(BuildContext context) {
    final offerController = TextEditingController(text: listing.priceInr.toString());
    final noteController = TextEditingController();
    var selectedWindow = 'Saturday, 10:00 AM – 12:00 PM';
    const windows = [
      'Today, 6:00 PM – 7:30 PM',
      'Tomorrow, 5:00 PM – 6:30 PM',
      'Saturday, 10:00 AM – 12:00 PM',
      'Sunday, 11:00 AM – 1:00 PM',
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            20,
            AppSpacing.lg,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Arrange Pickup', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                'Do not share phone numbers or home addresses in notes.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: offerController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Offer Price (INR)',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: selectedWindow,
                decoration: const InputDecoration(labelText: 'Preferred Pickup Window'),
                items: windows
                    .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => selectedWindow = v);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Note for seller (optional)',
                  hintText: 'e.g. Confirming fitment before pickup',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () async {
                  final price = int.tryParse(offerController.text.trim()) ?? listing.priceInr;
                  final error = await controller.sendPickupRequest(
                    listing: listing,
                    offeredPriceInr: price,
                    preferredWindow: selectedWindow,
                    note: noteController.text,
                  );
                  if (ctx.mounted) {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          error ?? 'Pickup request sent! Check the Requests tab.',
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Send Pickup Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoPhotoTile extends StatelessWidget {
  const _DemoPhotoTile({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: theme.colorScheme.primary),
          const SizedBox(height: AppSpacing.sm),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _VerificationRow extends StatelessWidget {
  const _VerificationRow({
    required this.label,
    required this.value,
    required this.status,
    required this.verified,
  });

  final String label;
  final String value;
  final String status;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          verified ? Icons.verified_outlined : Icons.info_outline,
          size: 18,
          color: verified ? Colors.green : theme.colorScheme.outline,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelMedium),
              Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              Text(
                status,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: verified ? Colors.green.shade700 : theme.colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
