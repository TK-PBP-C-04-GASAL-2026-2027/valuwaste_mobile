import 'package:flutter/material.dart';

import '../../../core/theme/vw_colors.dart';
import '../data/purchase_order.dart';

/// Satu baris pesanan, bentuknya dari daftar "Recent purchase orders".
class OrderRow extends StatelessWidget {
  const OrderRow({
    super.key,
    required this.order,
    this.showDivider = true,
    this.onTap,
  });

  final PurchaseOrder order;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    final style = TextStyle(
      fontSize: 14,
      height: 20 / 14,
      color: Theme.of(context).colorScheme.onSurface,
    );
    return InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: vw.line))
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              _pair(
                Text(
                  '#${order.code}',
                  style: style.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(order.statusLabel, style: style),
              ),
              const SizedBox(height: 6),
              _pair(
                Text(
                  order.title,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(PurchaseOrder.formatKg(order.quantityKg), style: style),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _pair(Widget left, Widget right) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 8),
        Expanded(child: right),
      ],
    );
  }
}
