import 'package:flutter/material.dart';

import '../data/request_detail.dart';
import '../data/waste_request.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class BundleItemTile extends StatelessWidget {
  const BundleItemTile({
    super.key,
    required this.item,
    required this.enabled,
    required this.onChangeQuantity,
    required this.onRemove,
  });

  final BundleItem item;

  final bool enabled;
  final VoidCallback onChangeQuantity;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final seller = [
      if (item.sellerName != null) item.sellerName!,
      if (item.location != null && item.location!.isNotEmpty) item.location!,
    ].join(', ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.listingTitle,
              style: theme.textTheme.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (seller.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(seller, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${formatKg(item.quantityKg)} kg x '
                    '${formatRupiah(item.pricePerKg)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Text(
                  formatRupiah(item.subtotal),
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
            if (enabled) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onChangeQuantity,
                      child: const Text('Change kg'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextButton(
                      onPressed: onRemove,
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                      child: const Text('Remove'),
                    ),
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

class RecommendationTile extends StatelessWidget {
  const RecommendationTile({
    super.key,
    required this.recommendation,
    required this.enabled,
    required this.onAdd,
  });

  final Recommendation recommendation;
  final bool enabled;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final r = recommendation;
    final seller = [
      if (r.sellerName != null) r.sellerName!,
      if (r.location != null && r.location!.isNotEmpty) r.location!,
    ].join(', ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (seller.isNotEmpty) seller,
                      '${formatKg(r.availableKg)} kg available, '
                          '${formatRupiah(r.pricePerKg)}/kg',
                    ].join('\n'),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: enabled ? onAdd : null,
              child: Text('Add ${formatKg(r.suggestedKg)} kg'),
            ),
          ],
        ),
      ),
    );
  }
}

class IssueNotice extends StatelessWidget {
  const IssueNotice({super.key, required this.issues});

  final List<BundleIssue> issues;

  @override
  Widget build(BuildContext context) {
    const amber = Color(0xFF8A5A12);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6E7C8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Check these sellers',
            style: TextStyle(fontWeight: FontWeight.w600, color: amber),
          ),
          const SizedBox(height: 4),
          for (final issue in issues)
            Text(
              '${issue.listingTitle}: ${issue.message}',
              style: const TextStyle(fontSize: 13, height: 18 / 13, color: amber),
            ),
        ],
      ),
    );
  }
}

/// Mengembalikan kg baru, atau null kalau dibatalkan.
Future<double?> showQuantityDialog(BuildContext context, BundleItem item) {
  return showDialog<double>(
    context: context,
    builder: (context) => _QuantityDialog(item: item),
  );
}

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog({required this.item});

  final BundleItem item;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kg = TextEditingController(
    text: formatKg(widget.item.quantityKg),
  );

  @override
  void dispose() {
    _kg.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(parseAmountInput(_kg.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change quantity'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _kg,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Quantity',
            suffixText: 'kg',
            helperText: widget.item.listingTitle,
          ),
          validator: (value) {
            final kg = parseAmountInput(value ?? '');
            if (kg == null) return 'Enter a number, up to 2 decimals.';
            if (kg < 0.01) return 'Quantity must be greater than 0 kg.';
            return null;
          },
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
