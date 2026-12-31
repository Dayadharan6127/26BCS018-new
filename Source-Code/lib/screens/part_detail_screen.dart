import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../utils/formatters.dart';

class PartDetailScreen extends StatelessWidget {
  const PartDetailScreen({
    super.key,
    required this.listing,
    required this.controller,
  });

  final PartListing listing;
  final MarketplaceController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeVehicle = controller.activeVehicle;
    final fits = listing.fitsVehicle(activeVehicle);

    return Scaffold(
      appBar: AppBar(title: const Text('Part Details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Row(
            children: [
              Chip(
                label: Text(listing.vehicleType == VehicleType.car ? 'Car Part' : 'Bike Part'),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text(conditionLabel(listing.condition)),
                visualDensity: VisualDensity.compact,
              ),
              if (listing.isDemoData) ...[
                const SizedBox(width: 8),
                Chip(
                  label: const Text('Fictional Demo'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  side: BorderSide.none,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            listing.title,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            formatInr(listing.priceInr),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(listing.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),

          // Fitment card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        fits ? Icons.verified : Icons.build_circle_outlined,
                        color: fits ? Colors.green : theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        fits
                            ? 'Matches your ${activeVehicle!.displayName}'
                            : 'Vehicle Fitment',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: listing.compatibleModels
                        .map((m) => Chip(label: Text(m), visualDensity: VisualDensity.compact))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Privacy-protected seller card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(child: Icon(Icons.person_outline)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              listing.sellerAlias,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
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
                      const SizedBox(width: 8),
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
                padding: const EdgeInsets.all(16),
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
            16,
            20,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Arrange Pickup',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Do not share phone numbers or home addresses in notes.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: offerController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Offer Price (INR)',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedWindow,
                decoration: const InputDecoration(
                  labelText: 'Preferred Pickup Window',
                  border: OutlineInputBorder(),
                ),
                items: windows
                    .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => selectedWindow = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Note for seller (optional)',
                  hintText: 'e.g. Confirming fitment before pickup',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final price = int.tryParse(offerController.text.trim()) ?? listing.priceInr;
                  await controller.sendPickupRequest(
                    listing: listing,
                    offeredPriceInr: price,
                    preferredWindow: selectedWindow,
                    note: noteController.text,
                  );
                  if (ctx.mounted) {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pickup request sent! Check the Requests tab.')),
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
