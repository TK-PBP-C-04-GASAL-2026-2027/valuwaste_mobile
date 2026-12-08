import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../widgets/listing_card.dart';
import 'listing_detail_page.dart';
import 'saved_items_page.dart';

class SearchListingsPage extends StatefulWidget {
  final List<MarketItem> categories;
  final SavedSearchAlert? initialAlert;
  final DiscoveryApi? api;

  const SearchListingsPage({
    super.key,
    this.categories = const [],
    this.initialAlert,
    this.api,
  });

  @override
  State<SearchListingsPage> createState() => _SearchListingsPageState();
}

class _SearchListingsPageState extends State<SearchListingsPage> {
  late final DiscoveryApi _api =
      widget.api ?? DiscoveryApi(context.read<CookieRequest>());

  final _keywordsController = TextEditingController();
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();
  final _minStockController = TextEditingController();
  final _maxStockController = TextEditingController();

  List<MarketItem> _categories = const [];
  List<MarketSupplierListing> _listings = const [];
  int _resultCount = 0;
  bool _loading = true;
  String? _error;

  String _draftCategory = 'All Categories';
  String _draftProvince = 'All Provinces';
  String _draftSortPrice = 'Default';
  String _draftSortStock = 'Default';

  String _appliedKeywords = '';
  String _appliedCategory = 'All Categories';
  int? _appliedCategoryId;
  String _appliedProvince = 'All Provinces';
  int? _appliedMinPrice;
  int? _appliedMaxPrice;
  int? _appliedMinStock;
  int? _appliedMaxStock;
  String _appliedSortPrice = 'Default';
  String _appliedSortStock = 'Default';

  static const _priceSorts = ['Default', 'Lowest Price', 'Highest Price'];
  static const _stockSorts = ['Default', 'Highest Stock', 'Lowest Stock'];

  @override
  void initState() {
    super.initState();
    _categories = widget.categories;
    final alert = widget.initialAlert;
    if (alert != null) {
      _keywordsController.text = alert.keywords;
      if (alert.minPrice != null) {
        _minPriceController.text = alert.minPrice.toString();
      }
      if (alert.maxPrice != null) {
        _maxPriceController.text = alert.maxPrice.toString();
      }
      if (alert.minStock != null) {
        _minStockController.text = alert.minStock.toString();
      }
      if (alert.maxStock != null) {
        _maxStockController.text = alert.maxStock.toString();
      }
      _draftCategory = alert.category;
      _draftProvince = alert.province;
      _draftSortPrice = alert.sortPrice;
      _draftSortStock = alert.sortStock;

      _appliedKeywords = alert.keywords;
      _appliedCategory = alert.category;
      _appliedCategoryId = alert.categoryId;
      _appliedProvince = alert.province;
      _appliedMinPrice = alert.minPrice;
      _appliedMaxPrice = alert.maxPrice;
      _appliedMinStock = alert.minStock;
      _appliedMaxStock = alert.maxStock;
      _appliedSortPrice = alert.sortPrice;
      _appliedSortStock = alert.sortStock;
    }
    _initData();
  }

  Future<void> _initData() async {
    if (_categories.isEmpty) {
      try {
        final cats = await _api.fetchMarkets();
        if (mounted) {
          setState(() => _categories = cats);
        }
      } catch (_) {
        // Continue with listing search even if categories fail to load.
      }
    }
    await _loadListings();
  }

  int? _resolveCategoryId(String categoryName) {
    if (categoryName == 'All Categories') return null;
    for (final cat in _categories) {
      if (cat.name == categoryName) return cat.id;
    }
    return _appliedCategoryId;
  }

  Future<void> _loadListings() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _api.searchListings(
        query: _appliedKeywords,
        categoryId: _resolveCategoryId(_appliedCategory),
        province: _appliedProvince,
        minPrice: _appliedMinPrice,
        maxPrice: _appliedMaxPrice,
        minStock: _appliedMinStock,
        maxStock: _appliedMaxStock,
        sortPrice: _appliedSortPrice,
        sortStock: _appliedSortStock,
      );
      if (!mounted) return;
      setState(() {
        _listings = res.results;
        _resultCount = res.count;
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

  @override
  void dispose() {
    _keywordsController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minStockController.dispose();
    _maxStockController.dispose();
    super.dispose();
  }

  void _applySearch() {
    _appliedKeywords = _keywordsController.text.trim();
    _appliedCategory = _draftCategory;
    _appliedCategoryId = _resolveCategoryId(_draftCategory);
    _appliedProvince = _draftProvince;
    _appliedMinPrice = int.tryParse(_minPriceController.text.trim());
    _appliedMaxPrice = int.tryParse(_maxPriceController.text.trim());
    _appliedMinStock = int.tryParse(_minStockController.text.trim());
    _appliedMaxStock = int.tryParse(_maxStockController.text.trim());
    _appliedSortPrice = _draftSortPrice;
    _appliedSortStock = _draftSortStock;
    _loadListings();
  }

  Future<void> _showSaveSearchDialog() async {
    _applySearch();
    final nameController = TextEditingController(
      text: _appliedKeywords.isNotEmpty
          ? _appliedKeywords
          : (_appliedCategory != 'All Categories'
              ? _appliedCategory
              : 'My Search Alert'),
    );

    final alertName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Search Alert'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Alert Name',
            hintText: 'e.g. Cheap PET in Depok',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(nameController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameController.dispose();

    if (alertName != null && alertName.isNotEmpty) {
      try {
        await SavedStore.instance.addSavedSearch(
          SavedSearchAlert(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: alertName,
            keywords: _appliedKeywords,
            categoryId: _resolveCategoryId(_appliedCategory),
            category: _appliedCategory,
            province: _appliedProvince,
            minPrice: _appliedMinPrice,
            maxPrice: _appliedMaxPrice,
            minStock: _appliedMinStock,
            maxStock: _appliedMaxStock,
            sortPrice: _appliedSortPrice,
            sortStock: _appliedSortStock,
          ),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Search "$alertName" saved to Saved Alerts')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;
    final categoryNames = <String>[
      'All Categories',
      ..._categories.map((m) => m.name),
    ];
    if (!categoryNames.contains(_draftCategory)) {
      categoryNames.add(_draftCategory);
    }

    InputDecoration fieldDecoration(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: vw.paper,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: vw.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: vw.ink2, width: 1.5),
          ),
        );

    return Scaffold(
      appBar: const VwAppBar(),
      body: RefreshIndicator(
        onRefresh: _loadListings,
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
                      TextButton(
                        onPressed: () => Navigator.of(context).popUntil(
                          (route) => route.isFirst,
                        ),
                        child: Text(
                          'Browse materials',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: vw.ink2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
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
                          'Search listings',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: vw.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (SavedStore.instance.isBuyerLoggedIn) ...[
                        const SizedBox(width: 4),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => SavedItemsPage(
                                  categories: _categories,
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
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                child: Text(
                  '← Back to Market Hubs',
                  style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const PageHeader(
              title: 'Direct Supplier Catalog',
              subtitle:
                  'Filter and buy ready-to-ship recyclable lots directly from independent sellers and facilities.',
            ),
            const SizedBox(height: 20),
            LabeledField(
              label: 'Keywords',
              child: TextField(
                controller: _keywordsController,
                onSubmitted: (_) => _applySearch(),
                decoration: fieldDecoration('Listing title or material name...'),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Material Category',
                    child: DropdownButtonFormField<String>(
                      initialValue: _draftCategory,
                      isExpanded: true,
                      decoration: fieldDecoration(''),
                      items: categoryNames
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _draftCategory = v);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LabeledField(
                    label: 'Seller Province',
                    child: DropdownButtonFormField<String>(
                      initialValue: _draftProvince,
                      isExpanded: true,
                      decoration: fieldDecoration(''),
                      items: allProvinceOptions
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(p, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _draftProvince = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LabeledField(
              label: 'Price Range (per kg)',
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minPriceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: fieldDecoration('Min Rp'),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('-'),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _maxPriceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: fieldDecoration('Max Rp'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LabeledField(
              label: 'Stock Volume (kg)',
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _minStockController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: fieldDecoration('Min Kg'),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('-'),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _maxStockController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: fieldDecoration('Max Kg'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Sort by Price',
                    child: DropdownButtonFormField<String>(
                      initialValue: _draftSortPrice,
                      isExpanded: true,
                      decoration: fieldDecoration(''),
                      items: _priceSorts
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _draftSortPrice = v);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LabeledField(
                    label: 'Sort by Stock',
                    child: DropdownButtonFormField<String>(
                      initialValue: _draftSortStock,
                      isExpanded: true,
                      decoration: fieldDecoration(''),
                      items: _stockSorts
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _draftSortStock = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ListenableBuilder(
              listenable: SavedStore.instance,
              builder: (context, _) {
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loading ? null : _applySearch,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: vw.paper,
                          side: BorderSide(color: vw.line),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Search Listings',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    if (SavedStore.instance.isBuyerLoggedIn) ...[
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _showSaveSearchDialog,
                        icon: Icon(
                          Icons.bookmark_add_outlined,
                          size: 18,
                          color: vw.ink,
                        ),
                        label: Text(
                          'Save Search',
                          style: TextStyle(
                            color: vw.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: vw.lime,
                          side: BorderSide(color: vw.lime),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              '$_resultCount Listing${_resultCount == 1 ? '' : 's'} Available',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: LoadingView(),
              )
            else if (_error != null)
              MessageView(
                title: 'Could not load listings',
                message: _error,
                actionLabel: 'Try again',
                onAction: _loadListings,
              )
            else if (_listings.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'No listings match your filter criteria.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 285,
                ),
                itemCount: _listings.length,
                itemBuilder: (context, index) {
                  final listing = _listings[index];
                  return ListingCard(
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
          ],
        ),
      ),
    );
  }
}
