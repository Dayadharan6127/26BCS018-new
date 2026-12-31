import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../theme/app_theme.dart';

class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key, required this.controller});

  final MarketplaceController controller;

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {
  bool _pickupReminders = true;
  bool _requestAlerts = true;
  bool _shareContactAfterAcceptance = false;

  String _formatVehicleTitle(VehicleProfile v) {
    final yearPart = v.year > 0 ? '${v.year} ' : '';
    final variantPart = v.variant.trim().isNotEmpty ? ' • ${v.variant.trim()}' : '';
    return '$yearPart${v.make} ${v.model}$variantPart';
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final activeId = controller.activeVehicle?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Garage')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Saved Vehicles (${controller.garage.length})',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddVehicleDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Vehicle'),
              ),
            ],
          ),
          Text(
            'Save multiple cars or bikes. Unknown year, variant, or engine details can be left blank.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (controller.garage.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('No vehicles saved yet. Tap "Add Vehicle" to start fitment checks.'),
            )
          else
            ...controller.garage.map((v) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        v.type == VehicleType.car ? Icons.directions_car : Icons.two_wheeler,
                        color: v.id == activeId ? theme.colorScheme.primary : null,
                      ),
                      title: Text(_formatVehicleTitle(v)),
                      subtitle: Text(
                        [
                          v.type == VehicleType.car ? 'Car' : 'Bike',
                          v.year > 0 ? '${v.year}' : 'Year unspecified',
                          v.variant.trim().isNotEmpty ? v.variant.trim() : 'Variant/engine unspecified',
                          if (v.id == activeId) 'Active',
                        ].join(' • '),
                      ),
                      onTap: () => controller.selectActiveVehicle(v.id),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Remove vehicle',
                        onPressed: () => controller.removeVehicle(v.id),
                      ),
                    ),
                  ),
                )),
          const SizedBox(height: AppSpacing.lg),

          // Notification & privacy preferences
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 4),
                  child: Text(
                    'Notifications & Privacy Controls',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                SwitchListTile(
                  title: const Text('Pickup reminders'),
                  subtitle: const Text('Remind me before agreed public meetup times'),
                  value: _pickupReminders,
                  onChanged: (v) => setState(() => _pickupReminders = v),
                ),
                SwitchListTile(
                  title: const Text('Incoming request alerts'),
                  subtitle: const Text('Notify when buyers send or update pickup requests'),
                  value: _requestAlerts,
                  onChanged: (v) => setState(() => _requestAlerts = v),
                ),
                SwitchListTile(
                  title: const Text('Share contact after acceptance only'),
                  subtitle: const Text('Home addresses and precise GPS are never shown publicly'),
                  value: _shareContactAfterAcceptance,
                  onChanged: (v) => setState(() => _shareContactAfterAcceptance = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Architecture & privacy summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prototype Privacy & Backend Architecture',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text('• Local-only mode backed by MarketplaceRepository interface.'),
                  const Text('• All demo listings and users are clearly labelled fictional data.'),
                  const Text(
                    '• Contact info & exact street addresses are masked; safe public meetup zones unlock only after request acceptance.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Local Data?'),
                  content: const Text(
                    'This clears your local demo changes and resets SpareSwap to its clean initial state.',
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete & Reset')),
                  ],
                ),
              );
              if (confirmed == true) {
                await controller.resetDemoData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Local data cleared and demo reset.')),
                  );
                }
              }
            },
            icon: const Icon(Icons.delete_sweep_outlined),
            label: const Text('Delete My Local Data'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () async {
              await controller.resetDemoData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fictional demo data reset.')),
                );
              }
            },
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset Demo Data'),
          ),
        ],
      ),
    );
  }

  void _showAddVehicleDialog(BuildContext context) {
    final makeController = TextEditingController();
    final modelController = TextEditingController();
    final yearController = TextEditingController();
    final variantController = TextEditingController();
    var type = VehicleType.car;

    showDialog<void>(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Vehicle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<VehicleType>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Vehicle Type'),
                  items: const [
                    DropdownMenuItem(value: VehicleType.car, child: Text('Car')),
                    DropdownMenuItem(value: VehicleType.bike, child: Text('Bike')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => type = v);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: makeController,
                  decoration: const InputDecoration(labelText: 'Make (required, e.g. Honda)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: modelController,
                  decoration: const InputDecoration(labelText: 'Model (required, e.g. City)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: yearController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Year (optional — leave blank if unknown)',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: variantController,
                  decoration: const InputDecoration(
                    labelText: 'Variant / Engine / Trim (optional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (makeController.text.trim().isEmpty || modelController.text.trim().isEmpty) return;
                // Keep unknown year as 0 rather than guessing a default year.
                final parsedYear = int.tryParse(yearController.text.trim()) ?? 0;
                await widget.controller.addVehicle(
                  type: type,
                  make: makeController.text,
                  model: modelController.text,
                  year: parsedYear,
                  variant: variantController.text,
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
