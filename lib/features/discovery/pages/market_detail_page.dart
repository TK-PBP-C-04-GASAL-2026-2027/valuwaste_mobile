import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/shell_scope.dart';
import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../../aggregation/data/aggregation_api.dart';
import '../../aggregation/pages/request_form_page.dart';
import '../data/discovery_api.dart';
import '../models/market_item.dart';
import '../models/saved_store.dart';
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
  final int categoryId;
  final MarketItem? initialMarket;
  final String initialProvince;
  final DiscoveryApi? api;

  const MarketDetailPage({
    super.key,
    required this.categoryId,
    this.initialMarket,
    this.initialProvince = 'All Provinces',
    this.api,
  });

  @override
  State<MarketDetailPage> createState() => _MarketDetailPageState();
}

class _MarketDetailPageState extends State<MarketDetailPage> {
  late final DiscoveryApi _api =
      widget.api ?? DiscoveryApi(context.read<CookieRequest>());
  late final TextEditingController _qtyController = TextEditingController();

  MarketDetailData? _detail;
  bool _loading = true;
  String? _error;
  int _targetQty = 100;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.fetchMarketDetail(
        widget.categoryId,
        province: widget.initialProvince,
      );
      if (!mounted) return;
      final available = data.market.totalStockKg;
      final initialQty = available >= 100 ? 100 : available;
      _targetQty = initialQty;
      _qtyController.text = initialQty.toString();
      setState(() {
        _detail = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<_TierAllocation> _calculateAllocations(MarketItem item) {
    int remaining = _targetQty.clamp(0, item.totalStockKg);
    final allocations = <_TierAllocation>[];

    for (final tier in item.tiers) {
      if (remaining <= 0) break;
      final taken = remaining < tier.supplyKg ? remaining : tier.supplyKg;
      if (taken <= 0) continue;
      allocations.add(
        _TierAllocation(kg: taken, pricePerKg: tier.pricePerKg),
      );
      remaining -= taken;
    }
    return allocations;
  }

  void _openBulkOrderForm(MarketItem item, int allocatedKg) {
    final request = context.read<CookieRequest>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestFormPage(
          api: AggregationApi(request),
          initialCategoryId: item.id,
          initialTargetKg: allocatedKg.toDouble(),
        ),
      ),
    );
  }

  void _goToProfileSignIn() {
    final scope = ShellScope.maybeOf(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    scope?.selectTab(4);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    final detail = _detail;
    final item = detail?.market ?? widget.initialMarket;

    return Scaffold(
      appBar: const VwAppBar(),
      body: RefreshIndicator(
        onRefresh: _loadDetail,
        child: ListView(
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
            if (_loading && item == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: LoadingView(),
              )
            else if (_error != null && detail == null)
              MessageView(
                title: 'Could not load market detail',
                message: _error,
                actionLabel: 'Try again',
                onAction: _loadDetail,
              )
            else if (item != null) ...[
              PageHeader(
                title: '${item.name} market',
                subtitle: item.sellerCount > 0
                    ? '${item.totalStockKg} kg available from ${item.sellerCount} seller${item.sellerCount == 1 ? '' : 's'}.${item.description.isNotEmpty ? ' ${item.description}' : ''}'
                    : 'Currently out of stock.${item.description.isNotEmpty ? ' ${item.description}' : ''}',
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: LoadingView(),
                )
              else
                ..._buildDetailContent(context, theme, vw, item, detail!),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDetailContent(
    BuildContext context,
    ThemeData theme,
    VwColors vw,
    MarketItem item,
    MarketDetailData detail,
  ) {
    final allocations = _calculateAllocations(item);
    final estimatedTotal =
        allocations.fold<int>(0, (sum, a) => sum + a.subtotal);
    final allocatedKg = allocations.fold<int>(0, (sum, a) => sum + a.kg);
    final otherMarkets = detail.otherMarkets;

    return [
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: _StatColumn(
              label: 'Lowest',
              value: item.startingPricePerKg > 0
                  ? '${formatRupiah(item.startingPricePerKg)}/kg'
                  : '—',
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
              value: item.avgPricePerKg > 0
                  ? formatRupiah(item.avgPricePerKg)
                  : '—',
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Divider(color: vw.line, height: 1),
      const SizedBox(height: 16),
      if (item.tiers.isEmpty) ...[
        MessageView(
          title: 'Currently Out of Stock',
          message:
              'There are no active listings for ${item.name} at the moment.',
        ),
      ] else ...[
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
                style: theme.textTheme.bodyMedium?.copyWith(color: vw.paper),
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
                  style: theme.textTheme.bodySmall?.copyWith(color: vw.lime),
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
                style: theme.textTheme.bodySmall?.copyWith(color: vw.head),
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
              ListenableBuilder(
                listenable: SavedStore.instance,
                builder: (context, _) {
                  if (SavedStore.instance.isBuyerLoggedIn) {
                    return FilledButton(
                      onPressed: allocatedKg > 0
                          ? () => _openBulkOrderForm(item, allocatedKg)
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
                    );
                  }
                  if (!SavedStore.instance.isAuthenticated) {
                    return FilledButton(
                      onPressed: _goToProfileSignIn,
                      style: FilledButton.styleFrom(
                        backgroundColor: vw.lime,
                        foregroundColor: vw.ink,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Sign in as Company Buyer to Order',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    );
                  }
                  return Text(
                    'Bulk ordering is only available for Company Buyer accounts.',
                    style: theme.textTheme.bodySmall?.copyWith(color: vw.head),
                  );
                },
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
          'Fair rotation system: listings cycle daily across verified suppliers.',
          style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
        ),
        const SizedBox(height: 12),
        if (item.listings.isEmpty)
          Text(
            'No individual listings available right now.',
            style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
          )
        else
          SizedBox(
            height: 285,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: item.listings.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final listing = item.listings[index];
                return ListingCard(
                  width: 185,
                  listing: listing,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ListingDetailPage(
                          listingId: listing.id,
                          initialListing: listing,
                          api: _api,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
      ],
      if (otherMarkets.isNotEmpty) ...[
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
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final other = otherMarkets[index];
              return InkWell(
                onTap: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => MarketDetailPage(
                        categoryId: other.id,
                        initialMarket: other,
                        initialProvince: widget.initialProvince,
                        api: _api,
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
                            other.startingPricePerKg > 0
                                ? 'Starting at ${formatRupiah(other.startingPricePerKg)}/kg'
                                : 'Out of stock',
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
    ];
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
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: vw.muted)),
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
