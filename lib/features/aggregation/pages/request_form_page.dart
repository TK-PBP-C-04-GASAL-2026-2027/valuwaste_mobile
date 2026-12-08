import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/page_header.dart';
import '../data/aggregation_api.dart';
import '../data/request_detail.dart';
import '../data/request_filters.dart';
import '../data/waste_request.dart';
import '../state/supply_preview_controller.dart';
import '../widgets/fulfilment_bar.dart';

class RequestFormPage extends StatelessWidget {
  const RequestFormPage({
    super.key,
    required this.api,
    this.categories = const [],
    this.initial,
    this.initialCategoryId,
    this.initialTargetKg,
  });

  final AggregationApi api;
  final List<WasteCategory> categories;

  /// Null saat membuat request baru.
  final WasteRequest? initial;
  final int? initialCategoryId;
  final double? initialTargetKg;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SupplyPreviewController>(
      create: (_) => SupplyPreviewController(api),
      child: _RequestForm(
        api: api,
        categories: categories,
        initial: initial,
        initialCategoryId: initialCategoryId,
        initialTargetKg: initialTargetKg,
      ),
    );
  }
}

class _RequestForm extends StatefulWidget {
  const _RequestForm({
    required this.api,
    required this.categories,
    required this.initial,
    this.initialCategoryId,
    this.initialTargetKg,
  });

  final AggregationApi api;
  final List<WasteCategory> categories;
  final WasteRequest? initial;
  final int? initialCategoryId;
  final double? initialTargetKg;

  @override
  State<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<_RequestForm> {
  // Nama field di JSON API.
  static const _fields = {
    'title',
    'category',
    'target_quantity_kg',
    'max_price_per_kg',
    'notes',
  };

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _target;
  late final TextEditingController _maxPrice;
  late final TextEditingController _notes;
  late List<WasteCategory> _categories = widget.categories;
  int? _categoryId;
  SupplyStrategy _strategy = SupplyStrategy.cheapest;
  Map<String, String> _serverErrors = const {};
  bool _saving = false;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _title = TextEditingController(text: initial?.title ?? '');
    _target = TextEditingController(
      text: initial != null
          ? formatKg(initial.targetKg)
          : (widget.initialTargetKg != null
              ? formatKg(widget.initialTargetKg!)
              : ''),
    );
    final maxPrice = initial?.maxPricePerKg;
    _maxPrice = TextEditingController(
      text: maxPrice == null ? '' : formatKg(maxPrice),
    );
    _notes = TextEditingController(text: initial?.notes ?? '');
    _categoryId = initial?.categoryId ?? widget.initialCategoryId;
    if (!_isEdit && _categories.isEmpty) _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await widget.api.fetchCategories();
      if (mounted) setState(() => _categories = categories);
    } catch (_) {
      // Dropdown dibiarkan kosong.
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _maxPrice.dispose();
    _notes.dispose();
    super.dispose();
  }

  double? get _maxPriceValue =>
      _maxPrice.text.trim().isEmpty ? null : parseAmountInput(_maxPrice.text);

  void _changed(String field) {
    // Hapus error server untuk kolom ini.
    if (_serverErrors.containsKey(field)) {
      setState(() => _serverErrors = Map.of(_serverErrors)..remove(field));
    }
    if (!_isEdit) {
      context.read<SupplyPreviewController>().update(
        categoryId: _categoryId,
        quantityKg: parseAmountInput(_target.text),
        maxPricePerKg: _maxPriceValue,
        strategy: _strategy,
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _serverErrors = const {});
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final target = parseAmountInput(_target.text)!;
      final RequestDetail detail;
      if (_isEdit) {
        detail = await widget.api.updateRequest(
          widget.initial!.id,
          title: _title.text.trim(),
          targetKg: target,
          maxPricePerKg: _maxPriceValue,
          notes: _notes.text.trim(),
        );
      } else {
        detail = await widget.api.createRequest(
          title: _title.text.trim(),
          categoryId: _categoryId!,
          targetKg: target,
          maxPricePerKg: _maxPriceValue,
          notes: _notes.text.trim(),
          strategy: _strategy,
        );
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Request updated.'
                : 'Request created. Seller supply has been combined.',
          ),
        ),
      );
      navigator.pop(detail);
    } on ValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _serverErrors = error.fieldErrors;
        _saving = false;
      });
      _formKey.currentState!.validate();
      // Error tanpa kolom ditampilkan di Snackbar.
      final other = error.fieldErrors.entries
          .where((e) => !_fields.contains(e.key))
          .map((e) => e.value);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            other.isNotEmpty ? other.first : 'Please fix the highlighted fields.',
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Something went wrong. Please try again.')),
      );
    }
  }

  String? _validateTitle(String? value) {
    if ((value ?? '').trim().length > 120) return 'Use 120 characters or fewer.';
    return _serverErrors['title'];
  }

  String? _validateCategory(int? value) {
    if (value == null) return 'Choose a material.';
    return _serverErrors['category'];
  }

  String? _validateTarget(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter the quantity you need.';
    final kg = parseAmountInput(text);
    if (kg == null) return 'Enter a number, up to 2 decimals.';
    if (kg < 0.01) return 'Quantity must be at least 0.01 kg.';
    return _serverErrors['target_quantity_kg'];
  }

  String? _validateMaxPrice(String? value) {
    final text = (value ?? '').trim();
    if (text.isNotEmpty && parseAmountInput(text) == null) {
      return 'Enter a number, up to 2 decimals.';
    }
    return _serverErrors['max_price_per_kg'];
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(title: const Text('ValuWaste')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: VwSpacing.page,
          children: [
            PageHeader(
              title: _isEdit ? 'Edit request' : 'Create request',
              subtitle: _isEdit
                  ? 'Changing the quantity or price returns the bundle to '
                        'draft so you can review it again.'
                  : 'Tell sellers what you need. We combine supply from '
                        'several sellers to reach your target.',
            ),
            const SizedBox(height: 24),
            LabeledField(
              label: 'Request title (optional)',
              child: TextFormField(
                controller: _title,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Example: PET supply for October',
                ),
                validator: _validateTitle,
                onChanged: (_) => _changed('title'),
              ),
            ),
            const SizedBox(height: VwSpacing.gap),
            if (_isEdit)
              LabeledField(
                label: 'Material category',
                child: Text(
                  '${widget.initial!.categoryName} (cannot be changed)',
                  style: TextStyle(color: muted),
                ),
              )
            else
              LabeledField(
                label: 'Material category',
                child: DropdownButtonFormField<int>(
                  initialValue: _categoryId,
                  isExpanded: true,
                  hint: const Text('Choose a material'),
                  items: [
                    for (final category in _categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(
                          category.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  validator: _validateCategory,
                  onChanged: (value) {
                    setState(() => _categoryId = value);
                    _changed('category');
                  },
                ),
              ),
            const SizedBox(height: VwSpacing.gap),
            LabeledField(
              label: 'Required quantity (kg)',
              child: TextFormField(
                controller: _target,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: '100',
                  suffixText: 'kg',
                ),
                validator: _validateTarget,
                onChanged: (_) => _changed('target_quantity_kg'),
              ),
            ),
            const SizedBox(height: VwSpacing.gap),
            LabeledField(
              label: 'Maximum price per kg (optional)',
              child: TextFormField(
                controller: _maxPrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Leave blank if you have no price limit',
                  prefixText: 'Rp ',
                ),
                validator: _validateMaxPrice,
                onChanged: (_) => _changed('max_price_per_kg'),
              ),
            ),
            const SizedBox(height: VwSpacing.gap),
            LabeledField(
              label: 'Notes for sellers (optional)',
              child: TextFormField(
                controller: _notes,
                minLines: 3,
                maxLines: 5,
                validator: (_) => _serverErrors['notes'],
                onChanged: (_) => _changed('notes'),
              ),
            ),
            if (!_isEdit) ...[
              const SizedBox(height: VwSpacing.gap),
              LabeledField(
                label: 'Supply priority',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final strategy in SupplyStrategy.values)
                      ChoiceChip(
                        label: Text(strategy.label),
                        selected: _strategy == strategy,
                        onSelected: (_) {
                          setState(() => _strategy = strategy);
                          _changed('strategy');
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _PreviewCard(),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEdit ? 'Save changes' : 'Create request'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard();

  static String _summary(SupplyPreview preview) {
    if (preview.sellerCount == 0) {
      return 'No matching supply yet. Sellers can still fill it later.';
    }
    final sellers = preview.sellerCount == 1
        ? '1 seller'
        : '${preview.sellerCount} sellers';
    final rest = preview.remainingKg > 0
        ? '${formatKg(preview.remainingKg)} kg still needed.'
        : 'Your target can be met.';
    return 'From $sellers, about ${formatRupiah(preview.totalCost)}. $rest';
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupplyPreviewController>();
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Available supply now', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            _content(controller, muted),
          ],
        ),
      ),
    );
  }

  Widget _content(SupplyPreviewController controller, TextStyle? muted) {
    final preview = controller.preview;
    if (controller.status == PreviewStatus.loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text('Checking seller supply...', style: muted),
        ],
      );
    }
    if (controller.status == PreviewStatus.failure) {
      return Text(
        controller.error ?? "Couldn't check supply right now.",
        style: muted,
      );
    }
    if (controller.status == PreviewStatus.ready && preview != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FulfilmentBar(
            fulfilledKg: preview.fulfilledKg,
            targetKg: preview.targetKg,
            percent: preview.fulfillmentPercent,
          ),
          const SizedBox(height: 8),
          Text(_summary(preview), style: muted),
        ],
      );
    }
    return Text(
      'Choose a material and quantity to see the supply available now.',
      style: muted,
    );
  }
}
