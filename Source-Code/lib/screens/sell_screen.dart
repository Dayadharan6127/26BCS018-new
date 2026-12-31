import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../services/photo_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/price_tag.dart';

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
  final _defectsController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _partNumberController = TextEditingController();
  final _modelsController = TextEditingController();
  final _areaController = TextEditingController();

  VehicleType _vehicleType = VehicleType.car;
  PartCategory _category = PartCategory.brakes;
  PartCondition _condition = PartCondition.good;
  ListingAvailability _availability = ListingAvailability.available;
  String? _editingListingId;
  final PhotoService _photoService = LocalDemoPhotoService();
  final List<PhotoAttachment> _photos = [];
  final Set<String> _draftTitles = {};

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _defectsController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _partNumberController.dispose();
    _modelsController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _titleController.clear();
    _descController.clear();
    _defectsController.clear();
    _priceController.clear();
    _quantityController.text = '1';
    _partNumberController.clear();
    _modelsController.clear();
    _areaController.clear();
    setState(() {
      _vehicleType = VehicleType.car;
      _category = PartCategory.brakes;
      _condition = PartCondition.good;
      _availability = ListingAvailability.available;
      _editingListingId = null;
      _photos.clear();
    });
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    final result = await _photoService.pickAndPreparePhoto(
      source: source,
      listingId: _editingListingId ?? 'draft',
    );
    if (!mounted) return;
    if (result.isSuccess && result.photo != null) {
      setState(() => _photos.add(result.photo!));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Could not attach photo.'),
        ),
      );
    }
  }

  Future<void> _removePhoto(PhotoAttachment photo) async {
    await _photoService.deletePhoto(photo.storagePath);
    if (mounted) {
      setState(() => _photos.removeWhere((p) => p.id == photo.id));
    }
  }

  void _showPhotoSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take Photo (Camera)'),
              subtitle: const Text('Compressed & stored privately; GPS metadata removed'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickPhoto(PhotoSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Compressed & stored privately; GPS metadata removed'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickPhoto(PhotoSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _loadForEdit(PartListing item) {
    _titleController.text = item.title;
    _descController.text = item.description;
    _priceController.text = item.priceInr.toString();
    _quantityController.text = item.quantity.toString();
    _partNumberController.text = item.partNumber;
    _modelsController.text = item.compatibleModels.join(', ');
    _areaController.text = item.approxArea;
    setState(() {
      _vehicleType = item.vehicleType;
      _category = item.category;
      _condition = item.condition;
      _availability = item.availability;
      _editingListingId = item.id;
    });
  }

  Future<void> _submit({required bool asDraft}) async {
    if (!_formKey.currentState!.validate()) return;
    final models = _modelsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final notes = [
      if (asDraft) '[DRAFT]',
      if (_defectsController.text.trim().isNotEmpty)
        'Known defects: ${_defectsController.text.trim()}',
      if (_descController.text.trim().isNotEmpty) _descController.text.trim(),
    ].join('\n');

    final title = _titleController.text.trim();
    final finalTitle = asDraft && !title.startsWith('[Draft] ') ? '[Draft] $title' : title;
    final price = int.parse(_priceController.text.trim());
    final qty = int.tryParse(_quantityController.text.trim()) ?? 1;
    final partNo = _partNumberController.text.trim();
    final wasEditing = _editingListingId != null;

    if (wasEditing) {
      await widget.controller.updateListing(
        PartListing(
          id: _editingListingId!,
          title: finalTitle,
          description: notes,
          vehicleType: _vehicleType,
          category: _category,
          condition: _condition,
          priceInr: price,
          quantity: qty < 1 ? 1 : qty,
          partNumber: partNo,
          availability: _availability,
          compatibleModels: models.isEmpty ? ['Universal'] : models,
          approxArea: _areaController.text.trim(),
          approxDistanceKm: 1.2,
          sellerAlias: 'You (Demo Seller)',
          sellerRating: 4.9,
          isMine: true,
          isDemoData: true,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      await widget.controller.createListing(
        title: finalTitle,
        description: notes,
        vehicleType: _vehicleType,
        category: _category,
        condition: _condition,
        priceInr: price,
        compatibleModels: models.isEmpty ? ['Universal'] : models,
        approxArea: _areaController.text,
      );
    }

    if (asDraft) _draftTitles.add(title);
    _clearForm();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            asDraft
                ? 'Draft saved locally.'
                : (wasEditing ? 'Listing updated!' : 'Demo listing published locally!'),
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(PartListing item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Listing?'),
        content: Text('Remove "${item.title}" from your local demo listings?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteListing(item.id);
      if (_editingListingId == item.id) _clearForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myListings = widget.controller.myListings;

    return Scaffold(
      appBar: AppBar(title: const Text('Sell a Part')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _editingListingId == null ? 'Guided Listing Form' : 'Edit Listing',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (_editingListingId != null)
                          TextButton(onPressed: _clearForm, child: const Text('Cancel Edit')),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Enter only an approximate zone — never your full address or phone number.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Photo preview strip backed by PhotoService (compressed, GPS-stripped, private storage)
                    Text('Photos (${_photos.length}/4 • Private Storage)', style: theme.textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Location metadata (EXIF GPS) is stripped automatically before saving.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 92,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          ..._photos.map(
                            (photo) => Container(
                              width: 96,
                              margin: const EdgeInsets.only(right: AppSpacing.sm),
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.photo_outlined, color: theme.colorScheme.primary),
                                        Text(
                                          '${(photo.sizeBytes / 1024).round()} KB',
                                          style: theme.textTheme.labelSmall,
                                        ),
                                        if (photo.locationMetadataStripped)
                                          Text(
                                            'GPS off',
                                            style: theme.textTheme.labelSmall?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontSize: 10,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    top: -6,
                                    right: -6,
                                    child: IconButton(
                                      icon: const Icon(Icons.close, size: 16),
                                      tooltip: 'Delete photo',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => _removePhoto(photo),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_photos.length < 4)
                            InkWell(
                              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                              onTap: _showPhotoSourceSheet,
                              child: Container(
                                width: 84,
                                decoration: BoxDecoration(
                                  border: Border.all(color: theme.colorScheme.outline),
                                  borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo_outlined, size: 20),
                                    SizedBox(height: 4),
                                    Text('Add', style: TextStyle(fontSize: 11)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Part Title'),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<VehicleType>(
                            initialValue: _vehicleType,
                            decoration: const InputDecoration(labelText: 'Vehicle'),
                            items: const [
                              DropdownMenuItem(value: VehicleType.car, child: Text('Car')),
                              DropdownMenuItem(value: VehicleType.bike, child: Text('Bike')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _vehicleType = v);
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: DropdownButtonFormField<PartCategory>(
                            initialValue: _category,
                            decoration: const InputDecoration(labelText: 'Category'),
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
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<PartCondition>(
                            initialValue: _condition,
                            decoration: const InputDecoration(labelText: 'Condition'),
                            items: PartCondition.values
                                .map((c) => DropdownMenuItem(value: c, child: Text(conditionLabel(c))))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _condition = v);
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Price (INR)',
                              prefixText: '₹ ',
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
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<ListingAvailability>(
                      initialValue: _availability,
                      decoration: const InputDecoration(labelText: 'Availability'),
                      items: const [
                        DropdownMenuItem(value: ListingAvailability.available, child: Text('Available')),
                        DropdownMenuItem(value: ListingAvailability.reserved, child: Text('Reserved')),
                        DropdownMenuItem(value: ListingAvailability.sold, child: Text('Sold')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _availability = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Quantity'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TextFormField(
                            controller: _partNumberController,
                            decoration: const InputDecoration(
                              labelText: 'Part No. (optional)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _modelsController,
                      decoration: const InputDecoration(
                        labelText: 'Compatible Models (comma-separated)',
                        hintText: 'e.g. Hyundai i20, Hyundai Venue',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _areaController,
                      decoration: const InputDecoration(
                        labelText: 'Approximate Area / Zone',
                        hintText: 'e.g. HSR Layout Zone',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Enter an approximate zone' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _defectsController,
                      decoration: const InputDecoration(
                        labelText: 'Known Defects (optional)',
                        hintText: 'e.g. Minor surface scratch on edge',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _descController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Description / Notes'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _submit(asDraft: true),
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save Draft'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _submit(asDraft: false),
                            icon: Icon(_editingListingId == null ? Icons.publish : Icons.check),
                            label: Text(_editingListingId == null ? 'Publish' : 'Update'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('My Listings (${myListings.length})', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (myListings.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('You have no active listings yet.'),
            )
          else
            ...myListings.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Row(
                        children: [
                          PriceTag(amountInr: item.priceInr),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              item.approxArea,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      trailing: Wrap(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: 'Edit listing',
                            onPressed: () => _loadForEdit(item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Delete listing',
                            onPressed: () => _confirmDelete(item),
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
