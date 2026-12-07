import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../models/market_item.dart';
import '../widgets/listing_card.dart';
import '../widgets/price_formatter.dart';
import 'listing_detail_page.dart';

class _TierAllocation {
  final int kg;
  final int pricePerKg;
  int get subtotal => kg * pricePerKg;

  const _TierAllocation({required this.kg, required this.pricePerKg});
}

class MarketDetailPage extends StatefulWidget {
  final MarketItem item;
  final List<MarketItem> allMarkets;

  const MarketDetailPage({
    super.key,
    required this.item,
    required this.allMarkets,
  });

  @override
  State<MarketDetailPage> createState() => _MarketDetailPageState();
}

class _MarketDetailPageState extends State<MarketDetailPage> {
  late final TextEditingController _qtyController;
  int _targetQty = 100;

  @override
  void initState() {
    super.initState();
    final initialQty =
        widget.item.totalStockKg >= 100 ? 100 : widget.item.totalStockKg;
    _targetQty = initialQty;
    _qtyController = TextEditingController(text: initialQty.toString());
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  List<_TierAllocation> _calculateAllocations() {
    int remaining = _targetQty.clamp(0, widget.item.totalStockKg);
    final allocations = <_TierAllocation>[];

    for (final tier in widget.item.tiers) {
      if (remaining <= 0) break;
      final taken = remaining < tier.supplyKg ? remaining : tier.supplyKg;
      allocations.add(
        _TierAllocation(kg: taken, pricePerKg: tier.pricePerKg),
      );
      remaining -= taken;
    }
    return allocations;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;
    final item = widget.item;

    final allocations = _calculateAllocations();
    final estimatedTotal =
        allocations.fold<int>(0, (sum, a) => sum + a.subtotal);
    final allocatedKg = allocations.fold<int>(0, (sum, a) => sum + a.kg);
    final otherMarkets =
        widget.allMarkets.where((m) => m.id != item.id).toList();

    return Scaffold(
      appBar: const VwAppBar(),
      body: ListView(
        padding: VwSpacing.page,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '← Back to Markets',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: vw.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          PageHeader(
            title: '${item.name} market',
            subtitle:
                '${item.totalStockKg} kg available from ${item.sellerCount} sellers. ${item.description}',
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatColumn(
                  label: 'Lowest',
                  value: '${formatRupiah(item.startingPricePerKg)}/kg',
                ),
              ),
              Expanded(
                child: _StatColumn(
                  label: 'Available',
                  value: '${item.totalStockKg} kg',
                ),
              ),
              Expanded(
                child: _StatColumn(
                  label: 'Avg price',
                  value: formatRupiah(item.avgPricePerKg),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: vw.line, height: 1),
          const SizedBox(height: 16),
          Text(
            'Live Supply & Price Tiers',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: vw.line),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: vw.head,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Price / kg',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: vw.ink2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Supply',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: vw.ink2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Sellers',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: vw.ink2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (int i = 0; i < item.tiers.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: vw.paper,
                      border: i == item.tiers.length - 1
                          ? null
                          : Border(bottom: BorderSide(color: vw.line)),
                      borderRadius: i == item.tiers.length - 1
                          ? const BorderRadius.vertical(
                              bottom: Radius.circular(5),
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            formatRupiah(item.tiers[i].pricePerKg),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text('${item.tiers[i].supplyKg} kg'),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text('${item.tiers[i].sellerCount}'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: vw.ink,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Target Quantity (kg)',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: vw.paper,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _qtyController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (val) {
                    setState(() {
                      _targetQty = int.tryParse(val) ?? 0;
                    });
                  },
                  decoration: InputDecoration(
                    suffixText: 'kg',
                    filled: true,
                    fillColor: vw.paper,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (_targetQty > item.totalStockKg) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Maximum available stock is ${item.totalStockKg} kg.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: vw.lime,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Divider(color: vw.ink2, height: 1),
                const SizedBox(height: 16),
                Text(
                  'ESTIMATED MATERIAL COST',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: vw.head,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(estimatedTotal),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: vw.lime,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'For $allocatedKg kg · before collection and fees',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: vw.head,
                  ),
                ),
                const SizedBox(height: 16),
                for (final alloc in allocations) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${alloc.kg} kg × ${formatRupiah(alloc.pricePerKg)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: vw.paper,
                          ),
                        ),
                        Text(
                          formatRupiah(alloc.subtotal),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: vw.paper,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: allocatedKg > 0
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Reviewing $allocatedKg kg ${item.name} order (${formatRupiah(estimatedTotal)})',
                              ),
                            ),
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: vw.lime,
                    foregroundColor: vw.ink,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    'Review $allocatedKg kg order',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Suppliers in this Market',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Listings sorted from best available rate.',
            style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 285,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: item.listings.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final listing = item.listings[index];
                return ListingCard(
                  width: 185,
                  listing: listing,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ListingDetailPage(
                          listing: listing,
                          allMarkets: widget.allMarkets,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Explore Other Materials',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 145,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: otherMarkets.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final other = otherMarkets[index];
                return InkWell(
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => MarketDetailPage(
                          item: other,
                          allMarkets: widget.allMarkets,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 185,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: vw.paper,
                      border: Border.all(color: vw.line),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                other.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: vw.head,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${other.totalStockKg} kg',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: vw.ink2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${other.sellerCount} sellers',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: vw.muted,
                              ),
                            ),
                            Text(
                              'Starting at ${formatRupiah(other.startingPricePerKg)}/kg',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Explore Market →',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: vw.ink2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;

  const _StatColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}