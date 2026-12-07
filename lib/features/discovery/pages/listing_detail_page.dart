import 'package:flutter/material.dart';
import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../models/market_item.dart';
import '../models/saved_store.dart';
import '../widgets/listing_card.dart';
import '../widgets/price_formatter.dart';
import 'market_detail_page.dart';
import 'seller_profile_page.dart';

class ListingDetailPage extends StatelessWidget {
  final MarketSupplierListing listing;
  final List<MarketItem> allMarkets;

  const ListingDetailPage({
    super.key,
    required this.listing,
    required this.allMarkets,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    final allListings = allMarkets.expand((m) => m.listings).toList();

    final moreFromSeller = allListings
        .where((l) => l.sellerName == listing.sellerName && l.id != listing.id)
        .toList();

    final similarListings = allListings
        .where(
          (l) =>
              l.categoryId == listing.categoryId &&
              l.sellerName != listing.sellerName,
        )
        .toList();

    final parentMarket = allMarkets.firstWhere(
      (m) => m.id == listing.categoryId,
      orElse: () => allMarkets.first,
    );

    void openSellerProfile() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SellerProfilePage(
            sellerName: listing.sellerName,
            city: listing.city,
            bannerColor: listing.bannerColor,
            allMarkets: allMarkets,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: const VwAppBar(),
      body: ListView(
        padding: VwSpacing.page,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '← Back',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: vw.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              if (SavedStore.instance.isBuyerLoggedIn)
                ListenableBuilder(
                  listenable: SavedStore.instance,
                  builder: (context, _) {
                    final saved =
                        SavedStore.instance.isBookmarked(listing.id);
                    return OutlinedButton.icon(
                      onPressed: () {
                        SavedStore.instance.toggleBookmark(listing);
                      },
                      icon: Icon(
                        saved ? Icons.bookmark : Icons.bookmark_border,
                        size: 18,
                        color: vw.ink,
                      ),
                      label: Text(
                        saved ? 'Saved' : 'Save Listing',
                        style: TextStyle(
                          color: vw.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: saved ? vw.lime : vw.paper,
                        side: BorderSide(color: saved ? vw.lime : vw.line),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          PageHeader(
            title: listing.title,
            subtitle:
                '${listing.categoryName} · Pickup at ${listing.city} · Last updated ${listing.updatedAt}',
          ),
          const SizedBox(height: 16),
          StripedBanner(
            baseColor: listing.bannerColor,
            label: listing.title,
            height: 200,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MetricBlock(
                  label: 'Unit Price',
                  value: formatRupiah(listing.pricePerKg),
                  sublabel: '/kg',
                ),
              ),
              Expanded(
                child: _MetricBlock(
                  label: 'In Stock',
                  value: '${listing.quantityKg} kg',
                ),
              ),
              Expanded(
                child: _MetricBlock(
                  label: 'Lot Value',
                  value: formatRupiah(listing.lotValue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: vw.line, height: 1),
          const SizedBox(height: 16),
          Text(
            'Condition & Specifications',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            listing.description,
            style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: openSellerProfile,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: vw.head,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SUPPLIER INFO',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: vw.muted,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        'View profile →',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: vw.ink2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    listing.sellerName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: vw.paper,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Verified Partner',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: vw.ink2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SupplierRow(label: 'Warehouse / Yard', value: listing.city),
                  Divider(color: vw.line, height: 20),
                  _SupplierRow(
                    label: 'Active Capacity',
                    value: listing.sellerCapacity,
                  ),
                  Divider(color: vw.line, height: 20),
                  _SupplierRow(
                    label: 'Member Since',
                    value: listing.sellerMemberSince,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: vw.ink,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Source larger volumes by combining this supplier\'s inventory with others in the market hub.',
                  style: theme.textTheme.bodySmall?.copyWith(color: vw.head),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MarketDetailPage(
                          item: parentMarket,
                          allMarkets: allMarkets,
                        ),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: vw.lime,
                    foregroundColor: vw.ink,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Explore Bulk Pooling →',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (moreFromSeller.isNotEmpty) ...[
            Text(
              'More Supplies from this Seller',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 285,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: moreFromSeller.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = moreFromSeller[index];
                  return ListingCard(
                    width: 185,
                    listing: item,
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => ListingDetailPage(
                            listing: item,
                            allMarkets: allMarkets,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
          if (similarListings.isNotEmpty) ...[
            Text(
              'Similar Listings from Other Suppliers',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 285,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: similarListings.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = similarListings[index];
                  return ListingCard(
                    width: 185,
                    listing: item,
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => ListingDetailPage(
                            listing: item,
                            allMarkets: allMarkets,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  final String label;
  final String value;
  final String? sublabel;

  const _MetricBlock({
    required this.label,
    required this.value,
    this.sublabel,
  });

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
        if (sublabel != null)
          Text(
            sublabel!,
            style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
          ),
      ],
    );
  }
}

class _SupplierRow extends StatelessWidget {
  final String label;
  final String value;

  const _SupplierRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: vw.muted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}