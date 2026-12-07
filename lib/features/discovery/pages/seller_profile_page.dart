import 'package:flutter/material.dart';
import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../models/market_item.dart';
import '../widgets/listing_card.dart';
import '../widgets/price_formatter.dart';
import 'listing_detail_page.dart';
import 'market_detail_page.dart';

class SellerProfilePage extends StatelessWidget {
  final String sellerName;
  final String city;
  final Color bannerColor;
  final List<MarketItem> allMarkets;

  const SellerProfilePage({
    super.key,
    required this.sellerName,
    required this.city,
    required this.bannerColor,
    required this.allMarkets,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    final sellerListings = allMarkets
        .expand((m) => m.listings)
        .where((l) => l.sellerName == sellerName)
        .toList();

    return Scaffold(
      appBar: const VwAppBar(),
      body: ListView(
        padding: VwSpacing.page,
        children: [
          // Breadcrumb / Back link
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '← Back to previous page',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: vw.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              Text(
                ' · Supplier Profile',
                style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Header Profil Seller (Avatar + Info)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 80,
                child: StripedBanner(
                  baseColor: bannerColor,
                  label: '',
                  height: 62,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VERIFIED SUPPLIER',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: vw.muted,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sellerName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$city · Recyclable Material Supplier',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: vw.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Dedicated waste aggregator providing clean, sorted, production-grade recyclable lots for recycling partners and industrial manufacturers.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),

          // About this Supplier
          Text(
            'About this Supplier',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Aggregates, sorts, and grades commercial waste across $city. Real-time inventory and pricing are updated live per material hub.',
            style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
          ),
          const SizedBox(height: 24),

          // Ready-to-Ship Inventory
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Ready-to-Ship Inventory ',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                TextSpan(
                  text: '(${sellerListings.length} active listings)',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: vw.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Tabel Inventory
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: vw.line),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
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
                        flex: 4,
                        child: Text(
                          'MATERIAL',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: vw.ink2,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'AVAILABLE',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: vw.ink2,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'PRICE / KG',
                          textAlign: TextAlign.right,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: vw.ink2,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (sellerListings.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No active listings at the moment.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: vw.muted,
                      ),
                    ),
                  )
                else
                  for (int i = 0; i < sellerListings.length; i++)
                    _InventoryRow(
                      listing: sellerListings[i],
                      isLast: i == sellerListings.length - 1,
                      onTapListing: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ListingDetailPage(
                              listing: sellerListings[i],
                              allMarkets: allMarkets,
                            ),
                          ),
                        );
                      },
                      onExploreMarket: () {
                        final parentMarket = allMarkets.firstWhere(
                          (m) => m.id == sellerListings[i].categoryId,
                          orElse: () => allMarkets.first,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MarketDetailPage(
                              item: parentMarket,
                              allMarkets: allMarkets,
                            ),
                          ),
                        );
                      },
                    ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Divider(color: vw.line, height: 1),
          const SizedBox(height: 20),

          // Buyer Ratings & Reviews
          Text(
            'Buyer Ratings & Reviews',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'No reviews yet',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Verified buyer feedback and transaction ratings will appear here once orders are completed.',
            style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _InventoryRow extends StatelessWidget {
  final MarketSupplierListing listing;
  final bool isLast;
  final VoidCallback onTapListing;
  final VoidCallback onExploreMarket;

  const _InventoryRow({
    required this.listing,
    required this.isLast,
    required this.onTapListing,
    required this.onExploreMarket,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    return InkWell(
      onTap: onTapListing,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: vw.paper,
          border: isLast ? null : Border(bottom: BorderSide(color: vw.line)),
          borderRadius: isLast
              ? const BorderRadius.vertical(bottom: Radius.circular(5))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.categoryName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        listing.title,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: vw.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${listing.quantityKg} kg',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    formatRupiah(listing.pricePerKg),
                    textAlign: TextAlign.right,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: onExploreMarket,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    'Explore Market →',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: vw.ink2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}