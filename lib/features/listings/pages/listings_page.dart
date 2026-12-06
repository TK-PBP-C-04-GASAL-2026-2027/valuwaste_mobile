import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vw_app_bar.dart';
import 'listing_form_page.dart';

import '../data/listings_api.dart';
import '../data/waste_listing.dart';

class ListingsPage extends StatefulWidget {
  const ListingsPage({super.key});

  @override
  State<ListingsPage> createState() => _ListingsPageState();
}

class _ListingsPageState extends State<ListingsPage> {
  late final ListingsApi _api = ListingsApi(context.read<CookieRequest>());

  late Future<List<WasteListing>> _future;

  String _search = '';
  final Set<int> _deletingIds = {};

  @override
  void initState() {
    super.initState();
    _future = _api.fetchListings();
  }

  Future<void> _reload() async {
    final future = _api.fetchListings();

    setState(() {
      _future = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  Future<void> _openNewListing() async {
    try {
      final categories = await _api.fetchCategories();

      if (!mounted) return;

      if (categories.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No categories available.')),
        );
        return;
      }

      final created = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ListingFormPage(api: _api, categories: categories),
        ),
      );

      if (!mounted) return;

      if (created == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listing created successfully.')),
        );

        await _reload();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _openEditListing(WasteListing listing) async {
    try {
      final categories = await _api.fetchCategories();

      if (!mounted) return;

      final updated = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => ListingFormPage(
            api: _api,
            categories: categories,
            listing: listing,
          ),
        ),
      );

      if (!mounted) return;

      if (updated == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listing updated successfully.')),
        );

        await _reload();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _deleteListing(WasteListing listing) async {
    if (_deletingIds.contains(listing.id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete listing?'),
          content: Text(
            'Are you sure you want to delete '
            '"${listing.title}"?\n\n'
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    if (_deletingIds.contains(listing.id)) return;

    setState(() {
      _deletingIds.add(listing.id);
    });

    try {
      await _api.deleteListing(listing.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Listing deleted successfully.')),
      );

      await _reload();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _deletingIds.remove(listing.id);
        });
      }
    }
  }

  String _formatNumber(double value) {
    final parts = value.toStringAsFixed(2).split('.');

    final integer = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );

    final decimal = parts[1].replaceFirst(RegExp(r'0+$'), '');

    return decimal.isEmpty ? integer : '$integer,$decimal';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const VwAppBar(),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<WasteListing>>(
          future: _future,
          builder: (context, snapshot) {
            final listings = snapshot.data ?? <WasteListing>[];

            final selling = listings
                .where((listing) => listing.isAvailable)
                .length;

            final paused = listings
                .where((listing) => listing.status == 'deactivated')
                .length;

            final search = _search.trim().toLowerCase();

            final filteredListings = listings.where((listing) {
              return listing.title.toLowerCase().contains(search) ||
                  listing.categoryName.toLowerCase().contains(search) ||
                  listing.description.toLowerCase().contains(search);
            }).toList();

            final hasData =
                snapshot.connectionState == ConnectionState.done &&
                !snapshot.hasError;

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: VwSpacing.page,
              children: [
                PageHeader(
                  title: 'My listings',
                  subtitle: hasData
                      ? '${listings.length} '
                            '${listings.length == 1 ? 'listing' : 'listings'}'
                            ' · $selling selling · $paused paused'
                      : 'Manage your waste inventory.',
                ),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: _openNewListing,
                  icon: const Icon(Icons.add),
                  label: const Text('New listing'),
                ),

                const SizedBox(height: 24),

                LabeledField(
                  label: 'Search',
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search material',
                    ),
                    onChanged: (value) {
                      setState(() {
                        _search = value;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 24),

                if (snapshot.connectionState != ConnectionState.done)
                  const LoadingView()
                else if (snapshot.hasError)
                  MessageView(
                    title: "Couldn't load your listings",
                    message: snapshot.error is ApiException
                        ? (snapshot.error as ApiException).message
                        : 'Something went wrong. '
                              'Please try again.',
                    actionLabel: 'Try again',
                    onAction: _reload,
                  )
                else if (listings.isEmpty)
                  const MessageView(
                    title: 'No listings yet',
                    message: 'Add your first material to start selling.',
                  )
                else if (filteredListings.isEmpty)
                  const MessageView(
                    title: 'No matching listings',
                    message: 'Try searching for another material.',
                  )
                else ...[
                  const Divider(),
                  for (final listing in filteredListings)
                    _buildListing(listing),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildListing(WasteListing listing) {
    final isDeleting = _deletingIds.contains(listing.id);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '${_formatNumber(listing.quantity)} kg'
                      ' · Rp${_formatNumber(listing.pricePerKg)}/kg',
                    ),

                    const SizedBox(height: 4),

                    Text(
                      listing.pickupLocation.isEmpty
                          ? 'Location not specified'
                          : listing.pickupLocation,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    listing.statusLabel,
                    style: const TextStyle(fontSize: 13),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: isDeleting
                        ? null
                        : () => _openEditListing(listing),
                    child: const Text('Edit'),
                  ),

                  TextButton(
                    onPressed: isDeleting
                        ? null
                        : () => _deleteListing(listing),
                    child: Text(
                      isDeleting ? 'Deleting...' : 'Delete',
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const Divider(),
      ],
    );
  }
}
