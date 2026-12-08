import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/shell_scope.dart';
import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../data/discovery_api.dart';
import '../models/market_item.dart';
import '../models/saved_store.dart';
import '../widgets/listing_card.dart';
import '../widgets/price_formatter.dart';
import 'market_detail_page.dart';
import 'seller_profile_page.dart';

class ListingDetailPage extends StatefulWidget {
  final int listingId;
  final MarketSupplierListing? initialListing;
  final DiscoveryApi? api;

  const ListingDetailPage({
    super.key,
    required this.listingId,
    this.initialListing,
    this.api,
  });

  @override
  State<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends State<ListingDetailPage> {
  late final DiscoveryApi _api =
      widget.api ?? DiscoveryApi(context.read<CookieRequest>());

  ListingDetailData? _detail;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.fetchListingDetail(widget.listingId);
      if (!mounted) return;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    final detail = _detail;
    final listing = detail?.listing ?? widget.initialListing;
    final isOwner = detail?.isOwner ?? listing?.isOwner ?? false;
    final available = detail?.available ?? listing?.available ?? true;
    final moreFromSeller = detail?.moreFromSeller ?? const [];
    final similarListings = detail?.similarListings ?? const [];

    void openSellerProfile(MarketSupplierListing item) {
      final sellerId = item.sellerId;
      if (sellerId == null) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SellerProfilePage(
            sellerId: sellerId,
            initialSellerName: item.sellerName,
            initialCity: item.sellerLocation ?? item.city,
            bannerColor: item.bannerColor,
            api: _api,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: const VwAppBar(),
      body: RefreshIndicator(
        onRefresh: _loadDetail,
        child: ListView(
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
                if (listing != null)
                  if (isOwner)
                    OutlinedButton(
                      onPressed: () {
                        final scope = ShellScope.maybeOf(context);
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        scope?.selectTab(1);
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: vw.paper,
                        side: BorderSide(color: vw.line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('Manage Listing'),
                    )
                  else
                    ListenableBuilder(
                      listenable: SavedStore.instance,
                      builder: (context, _) {
                        if (!SavedStore.instance.isBuyerLoggedIn) {
                          return const SizedBox.shrink();
                        }
                        final saved =
                            SavedStore.instance.isBookmarked(listing.id);
                        return OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              await SavedStore.instance.toggleBookmark(listing);
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('$e')),
                              );
                            }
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
            if (_loading && listing == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: LoadingView(),
              )
            else if (_error != null && detail == null)
              MessageView(
                title: 'Could not load listing',
                message: _error,
                actionLabel: 'Try again',
                onAction: _loadDetail,
              )
            else if (listing != null) ...[
              PageHeader(
                title: listing.title,
                subtitle: [
                  listing.categoryName,
                  if (listing.city.isNotEmpty) 'Pickup at ${listing.city}',
                  if (listing.updatedAt.isNotEmpty)
                    'Last updated ${listing.updatedAt}',
                ].join(' · '),
              ),
              if (!available) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: vw.head,
                    border: Border.all(color: vw.line),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'This listing is currently ${listing.status} and cannot be ordered yet.',
                    style: theme.textTheme.bodySmall?.copyWith(color: vw.ink2),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              StripedBanner(
                baseColor: listing.bannerColor,
                label: listing.title,
                height: 200,
                borderRadius: BorderRadius.circular(8),
                imageUrl: listing.imageUrl,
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
                      value: formatRupiah(detail?.stockValue ?? listing.lotValue),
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
                listing.description.isNotEmpty
                    ? listing.description
                    : 'Clean, pre-sorted from foreign contaminants, ready for industrial processing.',
                style: theme.textTheme.bodyMedium?.copyWith(color: vw.muted),
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: listing.sellerId != null
                    ? () => openSellerProfile(listing)
                    : null,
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
                          if (listing.sellerId != null)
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
                          decoration: listing.sellerId != null
                              ? TextDecoration.underline
                              : null,
                        ),
                      ),
                      if (listing.sellerVerified || listing.isNewSeller) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (listing.sellerVerified)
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
                            if (listing.isNewSeller)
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
                                  'New Supplier',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: vw.ink2,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      _SupplierRow(
                        label: 'Warehouse / Yard',
                        value: (listing.sellerLocation?.isNotEmpty ?? false)
                            ? listing.sellerLocation!
                            : listing.city,
                      ),
                      if (listing.sellerCapacity.isNotEmpty) ...[
                        Divider(color: vw.line, height: 20),
                        _SupplierRow(
                          label: 'Active Capacity',
                          value: listing.sellerCapacity,
                        ),
                      ],
                      if (listing.sellerMemberSince.isNotEmpty) ...[
                        Divider(color: vw.line, height: 20),
                        _SupplierRow(
                          label: 'Member Since',
                          value: listing.sellerMemberSince,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (available && !isOwner) ...[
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
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: vw.head,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MarketDetailPage(
                                categoryId: listing.categoryId,
                                initialMarket: detail?.market,
                                api: _api,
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
              ],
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
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final item = moreFromSeller[index];
                      return ListingCard(
                        width: 185,
                        listing: item,
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => ListingDetailPage(
                                listingId: item.id,
                                initialListing: item,
                                api: _api,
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
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final item = similarListings[index];
                      return ListingCard(
                        width: 185,
                        listing: item,
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => ListingDetailPage(
                                listingId: item.id,
                                initialListing: item,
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
            ],
          ],
        ),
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
