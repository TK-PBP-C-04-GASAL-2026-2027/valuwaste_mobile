import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../data/discovery_api.dart';
import '../models/market_item.dart';
import '../models/province_mapper.dart';
import '../models/saved_store.dart';
import '../widgets/market_card.dart';
import 'market_detail_page.dart';
import 'saved_items_page.dart';
import 'search_listings_page.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key, this.api});

  final DiscoveryApi? api;

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  final TextEditingController _searchController = TextEditingController();
  late final DiscoveryApi _api =
      widget.api ?? DiscoveryApi(context.read<CookieRequest>());

  String _draftProvince = 'All Provinces';
  String _draftSortPrice = 'Default';
  String _draftSortStock = 'Default';

  String _appliedSearch = '';
  String _appliedProvince = 'All Provinces';
  String _appliedSortPrice = 'Default';
  String _appliedSortStock = 'Default';

  List<MarketItem> _items = const [];
  List<MarketItem> _allCategories = const [];
  bool _loading = true;
  String? _error;

  static const List<String> _priceSortOptions = [
    'Default',
    'Lowest Price',
    'Highest Price',
  ];

  static const List<String> _stockSortOptions = [
    'Default',
    'Highest Stock',
    'Lowest Stock',
  ];

  @override
  void initState() {
    super.initState();
    SavedStore.instance.attachApi(_api);
    _loadMarkets();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMarkets() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await _api.fetchMarkets(
        query: _appliedSearch,
        province: _appliedProvince,
        sortPrice: _appliedSortPrice,
        sortStock: _appliedSortStock,
      );
      if (!mounted) return;
      final unfiltered = _appliedSearch.isEmpty &&
          _appliedProvince == 'All Provinces' &&
          _appliedSortPrice == 'Default' &&
          _appliedSortStock == 'Default';
      setState(() {
        _items = results;
        if (unfiltered || _allCategories.isEmpty) {
          _allCategories = results;
        }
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

  void _applyFilters() {
    _appliedSearch = _searchController.text.trim();
    _appliedProvince = _draftProvince;
    _appliedSortPrice = _draftSortPrice;
    _appliedSortStock = _draftSortStock;
    _loadMarkets();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    return Scaffold(
      appBar: const VwAppBar(),
      body: RefreshIndicator(
        onRefresh: _loadMarkets,
        child: ListView(
          padding: VwSpacing.page,
          children: [
            ListenableBuilder(
              listenable: SavedStore.instance,
              builder: (context, _) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: vw.lime,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Browse materials',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: vw.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SearchListingsPage(
                                categories: _allCategories,
                                api: _api,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Search listings',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: vw.ink2,
                          ),
                        ),
                      ),
                      if (SavedStore.instance.isBuyerLoggedIn) ...[
                        const SizedBox(width: 4),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SavedItemsPage(
                                  categories: _allCategories,
                                  api: _api,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            'Saved items & searches',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: vw.ink2,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            const PageHeader(
              title: 'Community Market',
              subtitle:
                  'Source bulk recyclables aggregated directly from verified local suppliers.',
            ),
            const SizedBox(height: 20),
            LabeledField(
              label: 'Search Material',
              child: TextField(
                controller: _searchController,
                onSubmitted: (_) => _applyFilters(),
                decoration: InputDecoration(
                  hintText: 'e.g. Cardboard, PET, Glass...',
                  filled: true,
                  fillColor: vw.paper,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: vw.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: vw.ink2, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            LabeledField(
              label: 'Warehouse Province',
              child: DropdownButtonFormField<String>(
                initialValue: _draftProvince,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: vw.paper,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: vw.line),
                  ),
                ),
                items: allProvinceOptions
                    .map(
                      (prov) => DropdownMenuItem(
                        value: prov,
                        child: Text(prov, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _draftProvince = val);
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Sort Starting Price',
                    child: DropdownButtonFormField<String>(
                      initialValue: _draftSortPrice,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: vw.paper,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide(color: vw.line),
                        ),
                      ),
                      items: _priceSortOptions
                          .map(
                            (opt) => DropdownMenuItem(
                              value: opt,
                              child: Text(opt, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _draftSortPrice = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LabeledField(
                    label: 'Sort Total Stock',
                    child: DropdownButtonFormField<String>(
                      initialValue: _draftSortStock,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: vw.paper,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide(color: vw.line),
                        ),
                      ),
                      items: _stockSortOptions
                          .map(
                            (opt) => DropdownMenuItem(
                              value: opt,
                              child: Text(opt, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _draftSortStock = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _loading ? null : _applyFilters,
                style: OutlinedButton.styleFrom(
                  backgroundColor: vw.paper,
                  side: BorderSide(color: vw.line),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: vw.head,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'MATERIAL MARKETS (${_items.length})',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: vw.ink2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Text(
                    'STARTING AT / KG',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: vw.ink2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: LoadingView(),
              )
            else if (_error != null)
              MessageView(
                title: 'Could not load markets',
                message: _error,
                actionLabel: 'Try again',
                onAction: _loadMarkets,
              )
            else if (_items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'No material markets match your filter criteria.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
                ),
              )
            else
              for (final item in _items)
                MarketCard(
                  item: item,
                  onExploreMarket: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MarketDetailPage(
                          categoryId: item.id,
                          initialMarket: item,
                          initialProvince: _appliedProvince,
                          api: _api,
                        ),
                      ),
                    );
                  },
                ),
          ],
        ),
      ),
    );
  }
}
