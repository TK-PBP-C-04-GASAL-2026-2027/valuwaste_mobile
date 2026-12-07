import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../data/aggregation_api.dart';
import '../data/request_detail.dart';
import '../data/waste_request.dart';
import '../state/request_detail_controller.dart';
import '../state/requests_controller.dart';
import '../widgets/bundle_widgets.dart';
import '../widgets/fulfilment_bar.dart';
import '../widgets/request_row.dart';
import 'request_form_page.dart';

class RequestDetailPage extends StatelessWidget {
  const RequestDetailPage({
    super.key,
    required this.api,
    required this.requestId,
    this.onChanged,
  });

  final AggregationApi api;
  final int requestId;

  final ValueChanged<WasteRequest>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RequestDetailController>(
      create: (_) =>
          RequestDetailController(api, requestId, onChanged: onChanged)..load(),
      child: _DetailView(api: api),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.api});

  final AggregationApi api;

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

  Future<void> _edit(BuildContext context, WasteRequest request) async {
    final controller = context.read<RequestDetailController>();
    final updated = await Navigator.of(context).push<RequestDetail>(
      MaterialPageRoute(
        builder: (_) => RequestFormPage(api: api, initial: request),
      ),
    );
    if (updated != null) controller.replace(updated);
  }

  Future<void> _cancel(BuildContext context) async {
    final controller = context.read<RequestDetailController>();
    final ok = await confirmAction(
      context,
      title: 'Cancel this request?',
      message:
          'Sellers in the bundle will be released. You cannot undo this.',
      confirmLabel: 'Cancel request',
    );
    if (!ok || !context.mounted) return;
    await _act(context, controller.cancelRequest, 'Request cancelled.');
  }

  Future<void> _changeQuantity(BuildContext context, BundleItem item) async {
    final controller = context.read<RequestDetailController>();
    final kg = await showQuantityDialog(context, item);
    if (kg == null || !context.mounted) return;
    await _act(
      context,
      () => controller.changeQuantity(item, kg),
      'Quantity updated to ${formatKg(kg)} kg.',
    );
  }

  Future<void> _clear(BuildContext context) async {
    final controller = context.read<RequestDetailController>();
    final ok = await confirmAction(
      context,
      title: 'Clear the bundle?',
      message: 'All sellers will be removed from this bundle.',
      confirmLabel: 'Clear bundle',
    );
    if (!ok || !context.mounted) return;
    await _act(context, controller.clearBundle, 'Bundle cleared.');
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RequestDetailController>();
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

  Widget _body(BuildContext context, RequestDetailController controller) {
    final detail = controller.detail;
    if (controller.status == LoadStatus.loading) {
      return const LoadingView();
    }
    if (controller.status == LoadStatus.failure) {
      return ListView(
        padding: VwSpacing.page,
        children: [
          MessageView(
            title: "Couldn't load this request",
            message: controller.error,
            actionLabel: 'Try again',
            onAction: controller.load,
          ),
        ],
      );
    }
    if (detail == null) {
      return const SizedBox.shrink();
    }
    return _content(context, controller, detail);
  }

  Widget _content(
    BuildContext context,
    RequestDetailController controller,
    RequestDetail detail,
  ) {
    final request = detail.request;
    final bundle = detail.bundle;
    final items = bundle?.items ?? const <BundleItem>[];
    final canEdit = request.canEdit;
    final enabled = canEdit && !controller.busy;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return ListView(
      padding: VwSpacing.page,
      children: [
        PageHeader(
          title: request.displayTitle,
          subtitle:
              '${request.categoryName}. Created ${formatDate(request.createdAt)}.',
        ),
        const SizedBox(height: VwSpacing.gap),
        Align(
          alignment: Alignment.centerLeft,
          child: StatusPill(request: request),
        ),
        const SizedBox(height: VwSpacing.gap),
        _SummaryCard(request: request, bundle: bundle),
        if (detail.issues.isNotEmpty) ...[
          const SizedBox(height: VwSpacing.gap),
          IssueNotice(issues: detail.issues),
        ],
        const SizedBox(height: 24),
        const SectionTitle('Sellers in this bundle'),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Text(
            canEdit
                ? 'No sellers yet. Add a recommended seller or rebuild the '
                      'bundle below.'
                : 'No sellers in this request.',
            style: muted,
          )
        else
          for (final item in items) ...[
            BundleItemTile(
              key: ValueKey('item-${item.id}'),
              item: item,
              enabled: enabled,
              onChangeQuantity: () => _changeQuantity(context, item),
              onRemove: () => _act(
                context,
                () => controller.removeItem(item),
                '${item.listingTitle} removed from the bundle.',
              ),
            ),
            const SizedBox(height: 12),
          ],
        if (canEdit) ...[
          if (detail.recommendations.isNotEmpty) ...[
            const SizedBox(height: 12),
            const SectionTitle('Recommended sellers'),
            const SizedBox(height: 4),
            Text('Sellers that can cover the remaining quantity.', style: muted),
            const SizedBox(height: 12),
            for (final recommendation in detail.recommendations) ...[
              RecommendationTile(
                recommendation: recommendation,
                enabled: enabled,
                onAdd: () => _act(
                  context,
                  () => controller.addRecommendation(recommendation),
                  '${recommendation.title} added to the bundle.',
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
          const SizedBox(height: 12),
          _RebuildPanel(
            current: bundle?.strategy ?? SupplyStrategy.cheapest,
            enabled: enabled,
            onRebuild: (strategy) => _act(
              context,
              () => controller.rebuild(strategy),
              'Bundle rebuilt: ${strategy.label.toLowerCase()}.',
            ),
          ),
          const SizedBox(height: 24),
          if (bundle != null && bundle.isReady)
            Text(
              'This bundle is ready for checkout. Continue in Transactions.',
              style: muted,
            )
          else
            FilledButton(
              onPressed: enabled && items.isNotEmpty
                  ? () => _act(
                      context,
                      controller.confirm,
                      'Bundle is ready for checkout.',
                    )
                  : null,
              child: const Text('Mark ready for checkout'),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: enabled ? () => _edit(context, request) : null,
                  child: const Text('Edit request'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: enabled && items.isNotEmpty
                      ? () => _clear(context)
                      : null,
                  child: const Text('Clear bundle'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: enabled ? () => _cancel(context) : null,
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            child: const Text('Cancel request'),
          ),
        ] else ...[
          const SizedBox(height: 12),
          Text(
            'This request is closed and can no longer be changed.',
            style: muted,
          ),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.request, required this.bundle});

  final WasteRequest request;
  final Bundle? bundle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final remaining = bundle?.remainingKg ?? request.targetKg;
    final rows = <String, String>{
      'Sellers': '${request.sellerCount}',
      'Estimated total': formatRupiah(request.totalCost),
      if (request.maxPricePerKg != null)
        'Max price': '${formatRupiah(request.maxPricePerKg!)}/kg',
      if (bundle != null) 'Priority': bundle!.strategy.label,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FulfilmentBar(
              fulfilledKg: request.fulfilledKg,
              targetKg: request.targetKg,
              percent: request.fulfillmentPercent,
            ),
            const SizedBox(height: 8),
            Text(
              remaining > 0
                  ? '${formatKg(remaining)} kg still needed.'
                  : 'Target met.',
              style: muted,
            ),
            const SizedBox(height: 12),
            for (final row in rows.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(row.key, style: muted)),
                    Text(row.value, style: theme.textTheme.labelMedium),
                  ],
                ),
              ),
            if (request.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Notes: ${request.notes}', style: muted),
            ],
          ],
        ),
      ),
    );
  }
}

class _RebuildPanel extends StatefulWidget {
  const _RebuildPanel({
    required this.current,
    required this.enabled,
    required this.onRebuild,
  });

  final SupplyStrategy current;
  final bool enabled;
  final ValueChanged<SupplyStrategy> onRebuild;

  @override
  State<_RebuildPanel> createState() => _RebuildPanelState();
}

class _RebuildPanelState extends State<_RebuildPanel> {
  late SupplyStrategy _selected = widget.current;

  Future<void> _rebuild() async {
    final ok = await confirmAction(
      context,
      title: 'Rebuild the bundle?',
      message:
          'Current sellers are replaced by a new combination using '
          '"${_selected.label}".',
      confirmLabel: 'Rebuild',
    );
    if (ok) widget.onRebuild(_selected);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Rebuild bundle'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final strategy in SupplyStrategy.values)
              ChoiceChip(
                label: Text(strategy.label),
                selected: _selected == strategy,
                onSelected: widget.enabled
                    ? (_) => setState(() => _selected = strategy)
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: widget.enabled ? _rebuild : null,
          child: const Text('Rebuild with this priority'),
        ),
      ],
    );
  }
}
