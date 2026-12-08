import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../data/discovery_api.dart';
import '../models/market_item.dart';
import '../models/saved_store.dart';
import '../widgets/listing_card.dart';
import '../widgets/price_formatter.dart';
import 'listing_detail_page.dart';
import 'search_listings_page.dart';

class SavedItemsPage extends StatefulWidget {
  final List<MarketItem> categories;
  final DiscoveryApi? api;

  const SavedItemsPage({
    super.key,
    this.categories = const [],
    this.api,
  });

  @override
  State<SavedItemsPage> createState() => _SavedItemsPageState();
}

class _SavedItemsPageState extends State<SavedItemsPage> {
  late final DiscoveryApi _api =
      widget.api ?? DiscoveryApi(context.read<CookieRequest>());
  final Map<int, TextEditingController> _noteControllers = {};

  @override
  void initState() {
    super.initState();
    SavedStore.instance.attachApi(_api);
    if (SavedStore.instance.isBuyerLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && SavedStore.instance.isBuyerLoggedIn) {
          SavedStore.instance.loadSavedData();
        }
      });
    }
  }

  TextEditingController _controllerFor(BookmarkedListing bookmark) {
    final existing = _noteControllers[bookmark.listing.id];
    if (existing != null) return existing;
    final created = TextEditingController(text: bookmark.note);
    _noteControllers[bookmark.listing.id] = created;
    return created;
  }

  @override
  void dispose() {
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _showEditAlertDialog(SavedSearchAlert alert) async {
    final controller = TextEditingController(text: alert.name);
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Saved Search'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Alert Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (updated != null && updated.isNotEmpty) {
      try {
        await SavedStore.instance.renameSavedSearch(alert.id, updated);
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

    return Scaffold(
      appBar: const VwAppBar(),
      body: ListenableBuilder(
        listenable: SavedStore.instance,
        builder: (context, _) {
          if (!SavedStore.instance.isBuyerLoggedIn) {
            return ListView(
              padding: VwSpacing.page,
              children: [
                MessageView(
                  title: 'Company Buyer Access Required',
                  message:
                      'Saved items and saved search alerts are only available for Company Buyer accounts.',
                  actionLabel: 'Back to Markets',
                  onAction: () => Navigator.of(context).popUntil(
                    (route) => route.isFirst,
                  ),
                ),
              ],
            );
          }

          final bookmarks = SavedStore.instance.bookmarks;
          final alerts = SavedStore.instance.savedSearches;
          final loading = SavedStore.instance.loading;
          final error = SavedStore.instance.error;

          return RefreshIndicator(
            onRefresh: () => SavedStore.instance.loadSavedData(),
            child: ListView(
              padding: VwSpacing.page,
              children: [
                SingleChildScrollView(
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
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => SearchListingsPage(
                                categories: widget.categories,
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
                          'Saved items & searches',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: vw.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Divider(color: vw.line, height: 1),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: PageHeader(
                        title: 'Saved',
                        subtitle:
                            'Keep track of materials and sellers you want to monitor, compare, or buy later.',
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).popUntil(
                        (route) => route.isFirst,
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: vw.paper,
                        side: BorderSide(color: vw.line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text('Browse Markets'),
                    ),
                  ],
                ),
                if (loading && bookmarks.isEmpty && alerts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: LoadingView(),
                  )
                else if (error != null && bookmarks.isEmpty && alerts.isEmpty)
                  MessageView(
                    title: 'Could not load saved items',
                    message: error,
                    actionLabel: 'Try again',
                    onAction: () => SavedStore.instance.loadSavedData(),
                  )
                else ...[
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Bookmarked Listings',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${bookmarks.length} saved ${bookmarks.length == 1 ? 'item' : 'items'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: vw.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(color: vw.line, height: 1),
                  if (bookmarks.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'No bookmarked listings yet. Tap the bookmark icon on any listing card to save it here.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: vw.muted,
                        ),
                      ),
                    )
                  else
                    for (final bookmark in bookmarks)
                      _BookmarkRow(
                        bookmark: bookmark,
                        noteController: _controllerFor(bookmark),
                        onTapListing: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ListingDetailPage(
                                listingId: bookmark.listing.id,
                                initialListing: bookmark.listing,
                                api: _api,
                              ),
                            ),
                          );
                        },
                        onSaveNote: () async {
                          final text = _controllerFor(bookmark).text.trim();
                          try {
                            await SavedStore.instance.updateBookmarkNote(
                              bookmark.listing.id,
                              text,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Note saved')),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('$e')),
                              );
                            }
                          }
                        },
                        onRemove: () async {
                          try {
                            await SavedStore.instance.removeBookmark(
                              bookmark.listing.id,
                            );
                            _noteControllers
                                .remove(bookmark.listing.id)
                                ?.dispose();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('$e')),
                              );
                            }
                          }
                        },
                      ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Saved Search Alerts',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${alerts.length} ${alerts.length == 1 ? 'alert' : 'alerts'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: vw.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(color: vw.line, height: 1),
                  if (alerts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'No saved search alerts yet. Save your filters from the Search listings page.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: vw.muted,
                        ),
                      ),
                    )
                  else
                    for (final alert in alerts)
                      _SavedSearchRow(
                        alert: alert,
                        matchCount: alert.countMatches(widget.categories),
                        onOpenSearch: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SearchListingsPage(
                                categories: widget.categories,
                                initialAlert: alert,
                                api: _api,
                              ),
                            ),
                          );
                        },
                        onEdit: () => _showEditAlertDialog(alert),
                        onDelete: () async {
                          try {
                            await SavedStore.instance
                                .deleteSavedSearch(alert.id);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('$e')),
                              );
                            }
                          }
                        },
                      ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BookmarkRow extends StatelessWidget {
  final BookmarkedListing bookmark;
  final TextEditingController noteController;
  final VoidCallback onTapListing;
  final VoidCallback onSaveNote;
  final VoidCallback onRemove;

  const _BookmarkRow({
    required this.bookmark,
    required this.noteController,
    required this.onTapListing,
    required this.onSaveNote,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;
    final item = bookmark.listing;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: vw.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTapListing,
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  child: StripedBanner(
                    baseColor: item.bannerColor,
                    label: '',
                    height: 36,
                    borderRadius: BorderRadius.circular(6),
                    imageUrl: item.imageUrl,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.categoryName}, ${formatRupiah(item.pricePerKg)}/kg · ${item.quantityKg} kg · ${item.city}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: vw.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: noteController,
                  decoration: InputDecoration(
                    hintText: 'Add a note...',
                    filled: true,
                    fillColor: vw.paper,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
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
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onSaveNote,
                style: OutlinedButton.styleFrom(
                  backgroundColor: vw.paper,
                  side: BorderSide(color: vw.line),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text('Save Note'),
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: onRemove,
                child: Text('Remove', style: TextStyle(color: vw.muted)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SavedSearchRow extends StatelessWidget {
  final SavedSearchAlert alert;
  final int matchCount;
  final VoidCallback onOpenSearch;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SavedSearchRow({
    required this.alert,
    required this.matchCount,
    required this.onOpenSearch,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vw = theme.extension<VwColors>()!;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: vw.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  alert.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$matchCount matching ${matchCount == 1 ? 'item' : 'items'}',
                style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            alert.filterSummary,
            style: theme.textTheme.bodySmall?.copyWith(color: vw.muted),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton(
                onPressed: onOpenSearch,
                style: OutlinedButton.styleFrom(
                  backgroundColor: vw.paper,
                  side: BorderSide(color: vw.line),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text('Open Search'),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onEdit,
                child: Text('Edit', style: TextStyle(color: vw.muted)),
              ),
              TextButton(
                onPressed: onDelete,
                child: Text('Delete', style: TextStyle(color: vw.muted)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
