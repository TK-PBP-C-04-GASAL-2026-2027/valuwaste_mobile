import 'package:flutter/material.dart';
import '../../../core/theme/vw_colors.dart';
import '../models/market_item.dart';
import '../models/saved_store.dart';
import 'price_formatter.dart';

class StripedBanner extends StatelessWidget {
  final Color baseColor;
  final String label;
  final double height;
  final BorderRadius borderRadius;
  final String? imageUrl;

  const StripedBanner({
    super.key,
    required this.baseColor,
    required this.label,
    this.height = 110,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(8)),
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return ClipRRect(
      borderRadius: borderRadius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: height,
            child: hasImage
                ? Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => CustomPaint(
                      painter: _DiagonalStripePainter(baseColor: baseColor),
                    ),
                  )
                : CustomPaint(
                    painter: _DiagonalStripePainter(baseColor: baseColor),
                  ),
          ),
          if (label.isNotEmpty)
            Container(
              color: vw.ink,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: vw.head,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DiagonalStripePainter extends CustomPainter {
  final Color baseColor;

  const _DiagonalStripePainter({required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = baseColor;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final stripePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..strokeWidth = 6;

    const spacing = 14.0;
    for (double x = -size.height; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_DiagonalStripePainter oldDelegate) =>
      oldDelegate.baseColor != baseColor;
}

class ListingCard extends StatelessWidget {
  final MarketSupplierListing listing;
  final VoidCallback onTap;
  final double? width;

  const ListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            color: vw.paper,
            border: Border.all(color: vw.line),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  StripedBanner(
                    baseColor: listing.bannerColor,
                    label: listing.title,
                    height: 105,
                    imageUrl: listing.imageUrl,
                  ),
                  ListenableBuilder(
                    listenable: SavedStore.instance,
                    builder: (context, _) {
                      if (!SavedStore.instance.isBuyerLoggedIn) {
                        return const SizedBox.shrink();
                      }
                      final saved = SavedStore.instance.isBookmarked(
                        listing.id,
                      );
                      return Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          color: saved ? vw.lime : vw.paper,
                          borderRadius: BorderRadius.circular(6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () async {
                              try {
                                final nowSaved = await SavedStore.instance
                                    .toggleBookmark(listing);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        nowSaved
                                            ? 'Saved "${listing.title}"'
                                            : 'Removed from Saved',
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(content: Text('$e')),
                                  );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                saved ? Icons.bookmark : Icons.bookmark_border,
                                size: 18,
                                color: vw.ink,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: formatRupiah(listing.pricePerKg),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: ' / kg',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: vw.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      listing.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${listing.quantityKg} kg, ${listing.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: vw.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Divider(color: vw.line, height: 1),
                    const SizedBox(height: 8),
                    Text(
                      listing.sellerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: vw.ink2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
