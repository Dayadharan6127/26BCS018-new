import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';

class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key, required this.controller});

  final MarketplaceController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeId = controller.activeVehicle?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('My Garage & Privacy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Saved Vehicles',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddVehicleDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
          ...controller.garage.map((v) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    v.type == VehicleType.car ? Icons.directions_car : Icons.two_wheeler,
                    color: v.id == activeId ? theme.colorScheme.primary : null,
                  ),
                  title: Text(v.displayName),
                  subtitle: Text(v.id == activeId ? 'Active for fitment checks' : 'Tap to set active'),
                  onTap: () => controller.selectActiveVehicle(v.id),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => controller.removeVehicle(v.id),
                  ),
                ),
              )),
          const SizedBox(height: 16),

          // Architecture & privacy summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prototype Privacy & Backend Architecture',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('• Local-only mode backed by MarketplaceRepository interface.'),
                  const Text('• All demo listings and users are clearly labelled fictional data.'),
                  const Text('• Contact info & exact street addresses are masked; safe public meetup zones unlock only after request acceptance.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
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
    final yearController = TextEditingController(text: '2023');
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
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: VehicleType.car, child: Text('Car')),
                    DropdownMenuItem(value: VehicleType.bike, child: Text('Bike')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => type = v);
                  },
                ),
                TextField(controller: makeController, decoration: const InputDecoration(labelText: 'Make (e.g. Honda)')),
                TextField(controller: modelController, decoration: const InputDecoration(labelText: 'Model (e.g. City)')),
                TextField(
                  controller: yearController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Year'),
                ),
                TextField(controller: variantController, decoration: const InputDecoration(labelText: 'Variant (optional)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (makeController.text.trim().isEmpty || modelController.text.trim().isEmpty) return;
                await controller.addVehicle(
                  type: type,
                  make: makeController.text,
                  model: modelController.text,
                  year: int.tryParse(yearController.text.trim()) ?? 2023,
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
