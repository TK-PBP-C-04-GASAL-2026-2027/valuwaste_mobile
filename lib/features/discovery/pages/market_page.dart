import 'package:flutter/material.dart';
import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../models/market_item.dart';
import '../models/province_mapper.dart';
import '../models/saved_store.dart';
import '../widgets/market_card.dart';
import 'market_detail_page.dart';
import 'saved_items_page.dart';
import 'search_listings_page.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  final TextEditingController _searchController = TextEditingController();
  String _draftProvince = 'All Provinces';
  String _draftSortPrice = 'Default';
  String _draftSortStock = 'Default';

  String _appliedSearch = '';
  String _appliedProvince = 'All Provinces';
  String _appliedSortPrice = 'Default';
  String _appliedSortStock = 'Default';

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

  static const List<MarketItem> _dummyItems = [
    MarketItem(
      id: 4,
      name: 'Kertas Campur',
      description:
          'Pooled inventory from 4 verified sellers. Koran, HVS, majalah, buku bekas.',
      totalStockKg: 227,
      sellerCount: 4,
      startingPricePerKg: 1250,
      avgPricePerKg: 1380,
      tiers: [
        PriceTier(pricePerKg: 1250, supplyKg: 40, sellerCount: 1),
        PriceTier(pricePerKg: 1400, supplyKg: 175, sellerCount: 3),
        PriceTier(pricePerKg: 1450, supplyKg: 12, sellerCount: 1),
      ],
      listings: [
        MarketSupplierListing(
          id: 27,
          categoryId: 4,
          categoryName: 'Kertas Campur',
          title: 'Koran bekas',
          pricePerKg: 1250,
          quantityKg: 40,
          city: 'Depok',
          sellerName: 'Mas Yudi',
          description: 'Kering, sudah diikat rapi dan dipisah dari sampah lain.',
          bannerColor: Color(0xFFD1CFC2),
        ),
        MarketSupplierListing(
          id: 29,
          categoryId: 4,
          categoryName: 'Kertas Campur',
          title: 'Koran bekas',
          pricePerKg: 1400,
          quantityKg: 15,
          city: 'Depok',
          sellerName: 'Bank Sampah Melati',
          description: 'Kering, dikemas dalam karung siap angkut.',
          bannerColor: Color(0xFFD1CFC2),
        ),
        MarketSupplierListing(
          id: 36,
          categoryId: 4,
          categoryName: 'Kertas Campur',
          title: 'Buku dan majalah bekas',
          pricePerKg: 1400,
          quantityKg: 90,
          city: 'Tangerang Selatan',
          sellerName: 'Koperasi Hijau Lestari',
          description: 'Sudah disortir dari plastik sampul.',
          bannerColor: Color(0xFFD1CFC2),
        ),
      ],
    ),
    MarketItem(
      id: 6,
      name: 'Kaca',
      description: 'Clear and sorted glass bottles from local collectors.',
      totalStockKg: 163,
      sellerCount: 4,
      startingPricePerKg: 1600,
      avgPricePerKg: 1750,
      tiers: [
        PriceTier(pricePerKg: 1600, supplyKg: 78, sellerCount: 2),
        PriceTier(pricePerKg: 1850, supplyKg: 85, sellerCount: 2),
      ],
      listings: [
        MarketSupplierListing(
          id: 44,
          categoryId: 6,
          categoryName: 'Kaca',
          title: 'Botol kaca bening',
          pricePerKg: 1650,
          quantityKg: 8,
          city: 'Jakarta Selatan',
          sellerName: 'Ibu Sari',
          description: 'Belum dicuci, sudah dipisah dari sampah lain.',
          bannerColor: Color(0xFF96C7B5),
        ),
        MarketSupplierListing(
          id: 38,
          categoryId: 6,
          categoryName: 'Kaca',
          title: 'Botol kaca bening',
          pricePerKg: 1600,
          quantityKg: 70,
          city: 'Jakarta Timur',
          sellerName: 'Pak Darto',
          description: 'Sudah disortir per warna bening, siap jemput.',
          bannerColor: Color(0xFF96C7B5),
        ),
      ],
    ),
    MarketItem(
      id: 3,
      name: 'Kardus',
      description: 'Dry flattened cardboard and parcel boxes.',
      totalStockKg: 212,
      sellerCount: 4,
      startingPricePerKg: 1950,
      avgPricePerKg: 2050,
      tiers: [
        PriceTier(pricePerKg: 1950, supplyKg: 160, sellerCount: 2),
        PriceTier(pricePerKg: 2200, supplyKg: 52, sellerCount: 2),
      ],
      listings: [
        MarketSupplierListing(
          id: 3,
          categoryId: 3,
          categoryName: 'Kardus',
          title: 'Kardus lipat kering',
          pricePerKg: 1950,
          quantityKg: 120,
          city: 'Bogor',
          sellerName: 'Bank Sampah Cempaka',
          description: 'Kardus kering sudah dilipat dan diikat.',
          bannerColor: Color(0xFFB58C5E),
        ),
      ],
    ),
    MarketItem(
      id: 1,
      name: 'Plastik PET',
      description: 'Clean and sorted PET plastic bottles and cups.',
      totalStockKg: 308,
      sellerCount: 4,
      startingPricePerKg: 2800,
      avgPricePerKg: 3350,
      tiers: [
        PriceTier(pricePerKg: 2800, supplyKg: 120, sellerCount: 1),
        PriceTier(pricePerKg: 3500, supplyKg: 98, sellerCount: 2),
        PriceTier(pricePerKg: 3700, supplyKg: 90, sellerCount: 1),
      ],
      listings: [
        MarketSupplierListing(
          id: 1,
          categoryId: 1,
          categoryName: 'Plastik PET',
          title: 'Gelas plastik PET',
          pricePerKg: 3700,
          quantityKg: 90,
          city: 'Jakarta Selatan',
          sellerName: 'Ibu Sari',
          description: 'Bersih dan siap angkut.',
          bannerColor: Color(0xFF8BB7CE),
        ),
      ],
    ),
    MarketItem(
      id: 2,
      name: 'Plastik HDPE',
      description: 'Unwashed and pre-sorted HDPE jerrycans and containers.',
      totalStockKg: 495,
      sellerCount: 5,
      startingPricePerKg: 3600,
      avgPricePerKg: 3900,
      tiers: [
        PriceTier(pricePerKg: 3600, supplyKg: 245, sellerCount: 2),
        PriceTier(pricePerKg: 4150, supplyKg: 250, sellerCount: 3),
      ],
      listings: [
        MarketSupplierListing(
          id: 2,
          categoryId: 2,
          categoryName: 'Plastik HDPE',
          title: 'Botol sampo HDPE',
          pricePerKg: 4350,
          quantityKg: 55,
          city: 'Jakarta Selatan',
          sellerName: 'Ibu Sari',
          description: 'Sudah dipisah dari tutup dan label.',
          bannerColor: Color(0xFFD6CA7E),
        ),
      ],
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    setState(() {
      _appliedSearch = _searchController.text.trim();
      _appliedProvince = _draftProvince;
      _appliedSortPrice = _draftSortPrice;
      _appliedSortStock = _draftSortStock;
    });
  }

  List<MarketItem> get _filteredItems {
    final items = _dummyItems.where((item) {
      final matchesSearch =
          item.name.toLowerCase().contains(_appliedSearch.toLowerCase());
      final matchesProvince = item.hasListingsInProvince(_appliedProvince);
      return matchesSearch && matchesProvince;
    }).toList();

    if (_appliedSortStock == 'Highest Stock') {
      items.sort((a, b) => b.totalStockKg.compareTo(a.totalStockKg));
    } else if (_appliedSortStock == 'Lowest Stock') {
      items.sort((a, b) => a.totalStockKg.compareTo(b.totalStockKg));
    }

    if (_appliedSortPrice == 'Lowest Price') {
      items.sort(
        (a, b) => a.startingPricePerKg.compareTo(b.startingPricePerKg),
      );
    } else if (_appliedSortPrice == 'Highest Price') {
      items.sort(
        (a, b) => b.startingPricePerKg.compareTo(a.startingPricePerKg),
      );
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;
    final items = _filteredItems;

    return Scaffold(
      appBar: const VwAppBar(),
      body: ListView(
        padding: VwSpacing.page,
        children: [
          SingleChildScrollView(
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
                        builder: (_) => const SearchListingsPage(
                          allMarkets: _dummyItems,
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
                          builder: (_) => const SavedItemsPage(
                            allMarkets: _dummyItems,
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
              value: _draftProvince,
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
                    value: _draftSortPrice,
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
                    value: _draftSortStock,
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
              onPressed: _applyFilters,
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
                  'MATERIAL MARKETS (${items.length})',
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
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'No material markets match your filter criteria.',
                style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
              ),
            )
          else
            for (final item in items)
              MarketCard(
                item: item,
                onExploreMarket: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MarketDetailPage(
                        item: item,
                        allMarkets: _dummyItems,
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}