import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_header.dart';

import '../data/listings_api.dart';
import '../data/waste_category.dart';
import '../data/waste_listing.dart';

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

class ListingFormPage extends StatefulWidget {
  const ListingFormPage({
    super.key,
    required this.api,
    required this.categories,
    this.listing,
    this.defaultAddress = '',
  });

  final ListingsApi api;
  final List<WasteCategory> categories;
  final WasteListing? listing;
  final String defaultAddress;

  @override
  State<ListingFormPage> createState() => _ListingFormPageState();
}

class _ListingFormPageState extends State<ListingFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();

  int? _categoryId;
  String _status = 'available';

  bool _isSaving = false;
  String? _error;
  XFile? _selectedImage;
  Uint8List? _imageBytes;

  final ImagePicker _picker = ImagePicker();

  bool get _isEditing => widget.listing != null;

  @override
  void initState() {
    super.initState();

    final listing = widget.listing;

    if (listing != null) {
      _titleController.text = listing.title;
      _descriptionController.text = listing.description;
      _quantityController.text = listing.quantity.toStringAsFixed(2);
      _priceController.text = listing.pricePerKg.toStringAsFixed(2);
      _locationController.text = listing.pickupLocation;

      _categoryId = listing.categoryId;
      _status = listing.status;
    } else {
      _locationController.text = widget.defaultAddress;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _locationController.dispose();

    super.dispose();
  }

  String? _validateNumber(
    String? value, {
    required int maxIntegerDigits,
    bool mustBePositive = false,
  }) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'This field is required.';
    }

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Enter a valid number with up to 2 decimals.';
    }

    final number = double.tryParse(text);

    if (number == null || !number.isFinite || number < 0) {
      return 'Enter a valid non-negative number.';
    }

    if (mustBePositive && number <= 0) {
      return 'Value must be greater than zero.';
    }

    if (text.split('.').first.length > maxIntegerDigits) {
      return 'The number is too large.';
    }

    return null;
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool numeric = false,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: LabeledField(
        label: label,
        child: TextFormField(
          controller: controller,
          enabled: !_isSaving,
          maxLines: maxLines,
          maxLength: maxLength,
          keyboardType: numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(hintText: hint, counterText: ''),
          validator:
              validator ??
              (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'This field is required.';
                }
                return null;
              },
          onChanged: (_) {
            setState(() {});
          },
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Could not select an image.';
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _imageBytes = null;
    });
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final fields = <String, String>{
      'title': _titleController.text.trim(),
      'category': _categoryId.toString(),
      'description': _descriptionController.text.trim(),
      'quantity': _quantityController.text.trim(),
      'price_per_kg': _priceController.text.trim(),
      'pickup_location': _locationController.text.trim(),
      'status': _status,
    };

    try {
      if (_isEditing) {
        await widget.api.updateListing(
          widget.listing!.id,
          fields,
          image: _selectedImage,
        );
      } else {
        await widget.api.createListing(fields, image: _selectedImage);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildImagePicker() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Show the material',
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 8),

          const Text(
            'Add a clear photo so buyers know what to expect.',
            style: TextStyle(color: AppColors.muted),
          ),

          const SizedBox(height: 12),

          if (_imageBytes == null &&
              widget.listing?.image?.isNotEmpty == true) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                widget.listing!.image!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Existing photo could not be displayed.'),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),
          ],

          if (_imageBytes != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                _imageBytes!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 12),
          ],

          OutlinedButton(
            style: OutlinedButton.styleFrom(backgroundColor: AppColors.paper),
            onPressed: _isSaving ? null : _pickImage,
            child: Text(
              _selectedImage != null ||
                      widget.listing?.image?.isNotEmpty == true
                  ? 'Change photo'
                  : 'Choose photo',
            ),
          ),

          if (_selectedImage != null)
            TextButton(
              onPressed: _isSaving ? null : _removeImage,
              child: const Text(
                'Remove photo',
                style: TextStyle(color: AppColors.danger),
              ),
            ),

          const SizedBox(height: 8),

          const Text(
            'JPG or PNG recommended',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _formatNumber(double value) {
    final parts = value.toStringAsFixed(2).split('.');

    final integer = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );

    final decimal = parts[1].replaceFirst(RegExp(r'0+$'), '');

    return decimal.isEmpty ? integer : '$integer,$decimal';
  }

  double _previewNumber(String text, {required int maxIntegerDigits}) {
    final error = _validateNumber(text, maxIntegerDigits: maxIntegerDigits);

    if (error != null) return 0;

    return double.tryParse(text.trim()) ?? 0;
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.head)),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(color: AppColors.cream),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final quantity = _previewNumber(
      _quantityController.text,
      maxIntegerDigits: 8,
    );

    final price = _previewNumber(_priceController.text, maxIntegerDigits: 10);

    final total = quantity * price;

    final title = _titleController.text.trim();
    final location = _locationController.text.trim();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR LISTING PREVIEW',
            style: TextStyle(
              color: AppColors.head,
              fontSize: 11,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            title.isEmpty ? 'Material title' : title,
            style: const TextStyle(color: AppColors.cream, fontSize: 22),
          ),

          const SizedBox(height: 12),

          Text(
            '${_formatNumber(quantity)} kg',
            style: const TextStyle(
              color: AppColors.lime,
              fontSize: 36,
              fontWeight: FontWeight.w500,
            ),
          ),

          const Text(
            'Available quantity',
            style: TextStyle(color: AppColors.head, fontSize: 12),
          ),

          const SizedBox(height: 16),

          const Divider(color: AppColors.ink2),

          const SizedBox(height: 8),

          _previewRow('Price per kg', 'Rp${_formatNumber(price)}'),

          _previewRow(
            'Pickup location',
            location.isEmpty ? 'Not specified' : location,
          ),

          _previewRow(
            'Status',
            _status == 'available'
                ? 'Available'
                : (WasteListing.statusLabels[_status] ?? _status),
          ),

          const Divider(color: AppColors.ink2),

          const SizedBox(height: 12),

          const Text(
            'Estimated listing value',
            style: TextStyle(color: AppColors.head, fontSize: 12),
          ),

          const SizedBox(height: 8),

          Text(
            total.isFinite ? 'Rp${_formatNumber(total)}' : 'Invalid amount',
            style: const TextStyle(color: AppColors.lime, fontSize: 26),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ValuWaste')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: VwSpacing.page,
          children: [
            PageHeader(
              title: _isEditing ? 'Edit listing' : 'List your materials',
              subtitle: _isEditing
                  ? 'Update your material information.'
                  : 'Share your available materials with buyers.',
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              'Material & quantity',
              'Tell buyers what material you have and how much is available.',
            ),

            _buildField(
              label: 'Listing name',
              controller: _titleController,
              hint: 'e.g. PET plastic',
              maxLength: 200,
            ),

            LabeledField(
              label: 'Material type',
              child: DropdownButtonFormField<int>(
                initialValue: _categoryId,
                isExpanded: true,
                hint: const Text('Select material type'),
                items: widget.categories.map((category) {
                  return DropdownMenuItem<int>(
                    value: category.id,
                    child: Text(category.name),
                  );
                }).toList(),
                onChanged: _isSaving
                    ? null
                    : (value) {
                        setState(() {
                          _categoryId = value;
                        });
                      },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a category.';
                  }
                  return null;
                },
              ),
            ),

            const SizedBox(height: 16),

            _buildField(
              label: 'Quantity (kg)',
              controller: _quantityController,
              hint: 'e.g. 140',
              numeric: true,
              validator: (value) => _validateNumber(
                value,
                maxIntegerDigits: 8,
                mustBePositive: _status == 'available',
              ),
            ),

            _buildField(
              label: 'Price per kg (Rp)',
              controller: _priceController,
              hint: 'e.g. 3200',
              numeric: true,
              validator: (value) => _validateNumber(
                value,
                maxIntegerDigits: 10,
                mustBePositive: true,
              ),
            ),

            const Divider(),
            const SizedBox(height: 16),

            _sectionTitle(
              'Pickup & condition',
              'Help buyers understand where and what they are collecting.',
            ),

            _buildField(
              label: 'Pickup location',
              controller: _locationController,
              hint: 'Enter pickup address',
              maxLength: 255,
              validator: (value) {
                final address = value?.trim() ?? '';

                if (address.isEmpty) {
                  return 'Pickup location is required.';
                }

                if (address.length > 255) {
                  return 'Please shorten the pickup address.';
                }

                return null;
              },
            ),

            if (!_isEditing && widget.defaultAddress.isNotEmpty) ...[
              const Text(
                'Pre-filled from your profile. '
                'You can change your pickup location.',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),

              const SizedBox(height: 16),
            ],

            _buildField(
              label: 'Material condition/description',
              controller: _descriptionController,
              hint: 'Describe your materials',
              maxLines: 4,
            ),

            LabeledField(
              label: 'Status',
              child: DropdownButtonFormField<String>(
                initialValue: _status,
                items: [
                  for (final status in <String>{
                    'available',
                    'draft',
                    'deactivated',
                    if (widget.listing != null) widget.listing!.status,
                  })
                    DropdownMenuItem<String>(
                      value: status,
                      child: Text(
                        status == 'available'
                            ? 'Available'
                            : (WasteListing.statusLabels[status] ?? status),
                      ),
                    ),
                ],
                onChanged: _isSaving
                    ? null
                    : (value) {
                        if (value == null) return;

                        setState(() {
                          _status = value;
                        });
                      },
              ),
            ),

            const SizedBox(height: 24),

            _buildImagePicker(),
            const SizedBox(height: 24),
            _buildPreview(),
            const SizedBox(height: 24),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),

            FilledButton(
              onPressed: _isSaving ? null : _submit,
              child: Text(
                _isSaving
                    ? (_isEditing ? 'Saving...' : 'Publishing...')
                    : (_isEditing ? 'Save changes' : 'Publish listing'),
              ),
            ),

            const SizedBox(height: 8),

            OutlinedButton(
              onPressed: _isSaving ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
