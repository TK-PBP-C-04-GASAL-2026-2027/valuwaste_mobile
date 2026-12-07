import 'package:flutter/material.dart';
import '../../../core/theme/vw_colors.dart';
import '../models/market_item.dart';
import 'price_formatter.dart';

class MarketCard extends StatelessWidget {
  final MarketItem item;
  final VoidCallback onExploreMarket;

  const MarketCard({
    super.key,
    required this.item,
    required this.onExploreMarket,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: vw.line, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: vw.head,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${item.totalStockKg} kg',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: vw.ink2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${item.totalStockKg} kg available · ${item.sellerCount} active suppliers',
            style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Starting at / kg',
                    style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(item.startingPricePerKg),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              OutlinedButton(
                onPressed: onExploreMarket,
                style: OutlinedButton.styleFrom(
                  backgroundColor: vw.paper,
                  side: BorderSide(color: vw.line),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text('Explore Market'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}