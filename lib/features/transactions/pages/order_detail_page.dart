import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../data/order_detail.dart';
import '../data/purchase_order.dart';
import '../data/transactions_api.dart';
import '../state/order_detail_controller.dart';
import '../state/orders_controller.dart';
import '../widgets/detail_parts.dart';
import '../widgets/tracking_steps.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({
    super.key,
    required this.api,
    required this.code,
    this.onChanged,
  });

  final TransactionsApi api;
  final String code;
  final ValueChanged<PurchaseOrder>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OrderDetailController>(
      create: (_) =>
          OrderDetailController(api, code, onChanged: onChanged)..load(),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  static Future<void> _act(
    BuildContext context,
    Future<String?> Function() action,
    String successMessage,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await action();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? successMessage)));
  }

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<OrderDetailController>().load(
      showSpinner: false,
    );
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _cancel(BuildContext context) async {
    final controller = context.read<OrderDetailController>();
    final ok = await confirmAction(
      context,
      title: 'Cancel this order?',
      message: 'Seller stock will be returned. You cannot undo this.',
      confirmLabel: 'Cancel order',
    );
    if (!ok || !context.mounted) return;
    await _act(context, controller.cancel, 'Order cancelled.');
  }

  Future<void> _confirmReceipt(BuildContext context) async {
    final controller = context.read<OrderDetailController>();
    final ok = await confirmAction(
      context,
      title: 'Confirm receipt?',
      message: 'Confirm only after every seller has delivered the materials.',
      confirmLabel: 'Confirm receipt',
    );
    if (!ok || !context.mounted) return;
    await _act(
      context,
      controller.confirmReceipt,
      'Receipt confirmed. Continue to the payment simulation.',
    );
  }

  Future<void> _pay(BuildContext context) async {
    final controller = context.read<OrderDetailController>();
    final ok = await confirmAction(
      context,
      title: 'Simulate payment?',
      message: 'This is a demo. No money is transferred.',
      confirmLabel: 'Simulate payment',
    );
    if (!ok || !context.mounted) return;
    await _act(context, controller.pay, 'Payment simulation recorded.');
  }

  Future<void> _reject(BuildContext context, OrderItem item) async {
    final controller = context.read<OrderDetailController>();
    final ok = await confirmAction(
      context,
      title: 'Reject this order?',
      message: '${PurchaseOrder.formatKg(item.quantityKg)} returns to your '
          'listing stock.',
      confirmLabel: 'Reject order',
    );
    if (!ok || !context.mounted) return;
    await _act(
      context,
      () => controller.reject(item),
      'Order rejected. Stock returned to the listing.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<OrderDetailController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('ValuWaste'),
        bottom: controller.busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(minHeight: 3),
              )
            : null,
      ),
      body: _body(context, controller),
    );
  }

  Widget _body(BuildContext context, OrderDetailController controller) {
    final detail = controller.detail;
    if (controller.state == LoadState.loading) return const LoadingView();
    if (controller.state == LoadState.failure || detail == null) {
      return ListView(
        padding: VwSpacing.page,
        children: [
          MessageView(
            title: "Couldn't load this order",
            message: controller.error,
            actionLabel: 'Try again',
            onAction: controller.load,
          ),
        ],
      );
    }
    final order = detail.order;
    final busy = controller.busy;
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: VwSpacing.page,
        children: [
          PageHeader(title: '#${order.code}', subtitle: order.title),
          const SizedBox(height: 12),
          _StatusChip(label: order.statusLabel),
          const SectionTitle('Tracking'),
          TrackingSteps(steps: detail.steps),
          const SectionTitle('Sellers'),
          for (final item in detail.items)
            _ItemCard(
              item: item,
              busy: busy,
              onAdvance: () => _act(
                context,
                () => controller.advance(item),
                '${item.material}: ${item.advanced().statusLabel.toLowerCase()}.',
              ),
              onReject: () => _reject(context, item),
            ),
          const SectionTitle('Cost'),
          PaperBox(
            child: Column(
              children: [
                InfoRow(
                  label: 'Quantity',
                  value: PurchaseOrder.formatKg(order.quantityKg),
                ),
                InfoRow(
                  label: 'Material',
                  value: PurchaseOrder.formatRupiah(detail.materialTotal),
                ),
                InfoRow(
                  label: 'Delivery',
                  value: PurchaseOrder.formatRupiah(detail.deliveryFee),
                ),
                InfoRow(
                  label: 'Platform fee',
                  value: PurchaseOrder.formatRupiah(detail.platformFee),
                ),
                InfoRow(
                  label: 'Total',
                  value: PurchaseOrder.formatRupiah(order.total),
                  bold: true,
                ),
              ],
            ),
          ),
          const SectionTitle('Delivery'),
          PaperBox(
            child: Column(
              children: [
                InfoRow(label: 'Buyer', value: detail.buyer),
                InfoRow(label: 'Address', value: detail.deliveryAddress),
                InfoRow(
                  label: 'Requested date',
                  value: PurchaseOrder.formatDate(detail.requestedDate),
                ),
              ],
            ),
          ),
          if (detail.canConfirmReceipt || detail.canPay || detail.canCancel)
            const SizedBox(height: 24),
          if (detail.canConfirmReceipt)
            FilledButton(
              onPressed: busy ? null : () => _confirmReceipt(context),
              child: const Text('Confirm receipt'),
            ),
          if (detail.canPay)
            FilledButton(
              onPressed: busy ? null : () => _pay(context),
              child: const Text('Simulate payment'),
            ),
          if (detail.canCancel)
            OutlinedButton(
              onPressed: busy ? null : () => _cancel(context),
              child: const Text('Cancel order'),
            ),
          const SectionTitle('History'),
          if (detail.events.isEmpty) const Text('No activity yet.'),
          for (final event in detail.events) _EventRow(event: event),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: vw.lime,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.busy,
    required this.onAdvance,
    required this.onReject,
  });

  final OrderItem item;
  final bool busy;
  final VoidCallback onAdvance;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    final next = item.nextLabel;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PaperBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.material, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(item.seller, style: TextStyle(fontSize: 13, color: vw.muted)),
            const SizedBox(height: 8),
            InfoRow(
              label:
                  '${PurchaseOrder.formatKg(item.quantityKg)} × '
                  '${PurchaseOrder.formatRupiah(item.pricePerKg)}',
              value: PurchaseOrder.formatRupiah(item.subtotal),
            ),
            InfoRow(label: 'Status', value: item.statusLabel),
            if (next != null || item.canReject) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (next != null)
                    FilledButton(
                      onPressed: busy ? null : onAdvance,
                      child: Text(next),
                    ),
                  if (item.canReject)
                    OutlinedButton(
                      onPressed: busy ? null : onReject,
                      child: const Text('Reject'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final OrderEvent event;

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(event.message),
          Text(
            PurchaseOrder.formatDate(event.time),
            style: TextStyle(fontSize: 12, color: vw.muted),
          ),
        ],
      ),
    );
  }
}
