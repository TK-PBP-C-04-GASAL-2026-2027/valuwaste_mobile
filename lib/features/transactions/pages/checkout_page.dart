import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../data/purchase_order.dart';
import '../data/ready_bundle.dart';
import '../data/transactions_api.dart';
import '../state/checkout_controller.dart';
import '../state/orders_controller.dart';
import '../widgets/detail_parts.dart';

/// Checkout bundle Modul 4. Mengembalikan OrderDetail kalau berhasil.
class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key, required this.api});

  final TransactionsApi api;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CheckoutController>(
      create: (_) => CheckoutController(api)..load(),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView();

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final TextEditingController _dateText = TextEditingController();
  DateTime? _date;
  bool _prefilled = false;

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    _dateText.dispose();
    super.dispose();
  }

  DateTime get _tomorrow {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? _tomorrow,
      firstDate: _tomorrow,
      lastDate: _tomorrow.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    context.read<CheckoutController>().clearFieldError('requested_date');
    setState(() {
      _date = picked;
      _dateText.text = PurchaseOrder.formatDate(picked);
    });
  }

  void _clearDate() {
    context.read<CheckoutController>().clearFieldError('requested_date');
    setState(() {
      _date = null;
      _dateText.clear();
    });
  }

  String? _validateAddress(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a delivery address.';
    if (text.length > 200) return 'Use 200 characters or fewer.';
    return context.read<CheckoutController>().fieldErrors['delivery_address'];
  }

  String? _validateNotes(String? value) {
    if ((value ?? '').trim().length > 200) {
      return 'Use 200 characters or fewer.';
    }
    return context.read<CheckoutController>().fieldErrors['notes'];
  }

  Future<void> _submit() async {
    final controller = context.read<CheckoutController>();
    // Pesan server lama tidak ikut dicek ulang.
    controller.clearFieldErrors();
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final error = await controller.submit(
      deliveryAddress: _address.text.trim(),
      requestedDate: _date,
      notes: _notes.text.trim(),
    );
    final created = controller.created;
    if (error == null && created != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Order #${created.order.code} placed. Sellers will confirm it first.',
          ),
        ),
      );
      navigator.pop(created);
      return;
    }
    if (!mounted) return;
    // Tampilkan pesan server di bawah field yang salah.
    _formKey.currentState?.validate();
    if (error != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CheckoutController>();
    if (controller.state == LoadState.ready &&
        !_prefilled &&
        _address.text.isEmpty) {
      _address.text = controller.defaultAddress;
      _prefilled = true;
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('ValuWaste'),
        bottom: controller.submitting
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(minHeight: 3),
              )
            : null,
      ),
      body: ListView(
        padding: VwSpacing.page,
        children: [
          const PageHeader(
            title: 'Check out a bundle',
            subtitle:
                'Bundles you marked ready on the Orders page appear here. '
                'Each seller confirms their part before pickup.',
          ),
          const SizedBox(height: 24),
          ..._content(controller),
        ],
      ),
    );
  }

  List<Widget> _content(CheckoutController controller) {
    if (controller.state == LoadState.loading) {
      return const [LoadingView()];
    }
    if (controller.state == LoadState.failure) {
      return [
        MessageView(
          title: "Couldn't load your bundles",
          message: controller.error,
          actionLabel: 'Try again',
          onAction: controller.load,
        ),
      ];
    }
    final selected = controller.selected;
    if (controller.bundles.isEmpty || selected == null) {
      return const [
        MessageView(
          title: 'No bundle is ready',
          message:
              'Open a waste request in Orders and mark its bundle ready '
              'for checkout.',
        ),
      ];
    }
    return [
      LabeledField(
        label: 'Bundle',
        child: DropdownButtonFormField<int>(
          initialValue: selected.id,
          isExpanded: true,
          items: [
            for (final bundle in controller.bundles)
              DropdownMenuItem(value: bundle.id, child: Text(bundle.title)),
          ],
          onChanged: controller.submitting ? null : controller.select,
        ),
      ),
      const SizedBox(height: 16),
      _CostSummary(bundle: selected),
      const SizedBox(height: 24),
      Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(
              label: 'Delivery address',
              child: TextFormField(
                controller: _address,
                maxLength: 200,
                validator: _validateAddress,
                onChanged: (_) =>
                    controller.clearFieldError('delivery_address'),
                decoration: const InputDecoration(
                  hintText: 'Example: PT Circular Works, Cikarang',
                ),
              ),
            ),
            const SizedBox(height: 8),
            LabeledField(
              label: 'Requested date (optional)',
              child: TextFormField(
                controller: _dateText,
                readOnly: true,
                onTap: _pickDate,
                validator: (_) => controller.fieldErrors['requested_date'],
                decoration: InputDecoration(
                  hintText: 'Tomorrow or later',
                  suffixIcon: _date == null
                      ? null
                      : TextButton(
                          onPressed: _clearDate,
                          child: const Text('Clear'),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Notes for sellers (optional)',
              child: TextFormField(
                controller: _notes,
                maxLength: 200,
                validator: _validateNotes,
                onChanged: (_) => controller.clearFieldError('notes'),
                decoration: const InputDecoration(
                  hintText: 'Example: arrange pickup after 1 pm',
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: controller.submitting ? null : _submit,
              child: const Text('Place order'),
            ),
          ],
        ),
      ),
    ];
  }
}

class _CostSummary extends StatelessWidget {
  const _CostSummary({required this.bundle});

  final ReadyBundle bundle;

  @override
  Widget build(BuildContext context) {
    return PaperBox(
      child: Column(
        children: [
          InfoRow(label: 'Material', value: bundle.category),
          InfoRow(
            label: 'Quantity',
            value: PurchaseOrder.formatKg(bundle.quantityKg),
          ),
          InfoRow(label: 'Sellers', value: '${bundle.sellerCount}'),
          InfoRow(
            label: 'Material cost',
            value: PurchaseOrder.formatRupiah(bundle.materialTotal),
          ),
          InfoRow(
            label: 'Delivery (estimate)',
            value: PurchaseOrder.formatRupiah(bundle.deliveryFee),
          ),
          InfoRow(
            label: 'Platform fee',
            value: PurchaseOrder.formatRupiah(bundle.platformFee),
          ),
          InfoRow(
            label: 'Total (estimate)',
            value: PurchaseOrder.formatRupiah(bundle.total),
            bold: true,
          ),
        ],
      ),
    );
  }
}
