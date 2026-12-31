import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../utils/formatters.dart';

class SellScreen extends StatefulWidget {
  const SellScreen({super.key, required this.controller});

  final MarketplaceController controller;

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _modelsController = TextEditingController();
  final _areaController = TextEditingController();

  VehicleType _vehicleType = VehicleType.car;
  PartCategory _category = PartCategory.brakes;
  PartCondition _condition = PartCondition.good;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _modelsController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final models = _modelsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    await widget.controller.createListing(
      title: _titleController.text,
      description: _descController.text,
      vehicleType: _vehicleType,
      category: _category,
      condition: _condition,
      priceInr: int.parse(_priceController.text.trim()),
      compatibleModels: models.isEmpty ? ['Universal'] : models,
      approxArea: _areaController.text,
    );

    _titleController.clear();
    _descController.clear();
    _priceController.clear();
    _modelsController.clear();
    _areaController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo listing published locally!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myListings = widget.controller.myListings;

    return Scaffold(
      appBar: AppBar(title: const Text('Sell a Part')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Create Listing (Demo Mode)',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter only an approximate neighborhood zone — never your full street address or phone number.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Part Title',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<VehicleType>(
                            initialValue: _vehicleType,
                            decoration: const InputDecoration(
                              labelText: 'Vehicle',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(value: VehicleType.car, child: Text('Car')),
                              DropdownMenuItem(value: VehicleType.bike, child: Text('Bike')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _vehicleType = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<PartCategory>(
                            initialValue: _category,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                            ),
                            items: PartCategory.values
                                .map((c) => DropdownMenuItem(value: c, child: Text(categoryLabel(c))))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _category = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<PartCondition>(
                            initialValue: _condition,
                            decoration: const InputDecoration(
                              labelText: 'Condition',
                              border: OutlineInputBorder(),
                            ),
                            items: PartCondition.values
                                .map((c) => DropdownMenuItem(value: c, child: Text(conditionLabel(c))))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _condition = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Price (INR)',
                              prefixText: '₹ ',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final parsed = int.tryParse(v?.trim() ?? '');
                              if (parsed == null || parsed <= 0) return 'Valid price';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _modelsController,
                      decoration: const InputDecoration(
                        labelText: 'Compatible Models (comma-separated)',
                        hintText: 'e.g. Hyundai i20, Hyundai Venue',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _areaController,
                      decoration: const InputDecoration(
                        labelText: 'Approximate Area / Zone',
                        hintText: 'e.g. HSR Layout Zone',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter an approximate zone' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Condition Notes',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Publish Demo Listing'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'My Listings (${myListings.length})',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (myListings.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('You have no active listings yet.'),
            )
          else
            ...myListings.map((item) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(item.title),
                    subtitle: Text('${formatInr(item.priceInr)} • ${item.approxArea}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Remove listing',
                      onPressed: () => widget.controller.deleteListing(item.id),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
