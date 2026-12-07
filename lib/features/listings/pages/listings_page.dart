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
import 'categories_page.dart';
import '../data/waste_category.dart';

class ListingsPage extends StatefulWidget {
  const ListingsPage({super.key});

  @override
  State<ListingsPage> createState() => _ListingsPageState();
}

class _ListingsPageState extends State<ListingsPage> {
  late final ListingsApi _api = ListingsApi(context.read<CookieRequest>());

  late Future<List<WasteListing>> _future;
  late Future<bool> _adminFuture;
  List<WasteCategory>? _masterCategories;

  String _search = '';
  int _categoryFilter = 0;
  String _statusFilter = '';
  final Set<int> _deletingIds = {};

  @override
  void initState() {
    super.initState();
    _future = _api.fetchListings();
    _adminFuture = _api.isAdmin();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _api.fetchCategories();

      if (!mounted) return;

      setState(() {
        _masterCategories = categories;

        if (_categoryFilter != 0 &&
            !categories.any((category) => category.id == _categoryFilter)) {
          _categoryFilter = 0;
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _masterCategories = null;
      });
    }
  }

  Future<void> _reload() async {
    final future = _api.fetchListings();
    final categoriesFuture = _loadCategories();

    setState(() {
      _future = future;
      _adminFuture = _api.isAdmin();
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }

    await categoriesFuture;
  }

  Future<void> _openCategories() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (context) => CategoriesPage(api: _api)),
    );

    if (!mounted) return;
    await _reload();
  }

  Future<void> _openNewListing() async {
    try {
      final categories = await _api.fetchCategories();
      final address = await _api.fetchProfileAddress();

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
          builder: (context) => ListingFormPage(
            api: _api,
            categories: categories,
            defaultAddress: address,
          ),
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

            final search = _search.trim().toLowerCase();

            final categories = <int, String>{
              if (_masterCategories != null)
                for (final category in _masterCategories!)
                  category.id: category.name
              else
                for (final listing in listings)
                  listing.categoryId: listing.categoryName,
            };

            final categoryEntries = categories.entries.toList()
              ..sort((a, b) => a.value.compareTo(b.value));

            final selectedCategory = categories.containsKey(_categoryFilter)
                ? _categoryFilter
                : 0;

            final filteredListings = listings.where((listing) {
              final matchesSearch =
                  listing.title.toLowerCase().contains(search) ||
                  listing.categoryName.toLowerCase().contains(search) ||
                  listing.description.toLowerCase().contains(search);

              final matchesCategory =
                  selectedCategory == 0 ||
                  listing.categoryId == selectedCategory;

              final matchesStatus =
                  _statusFilter.isEmpty || listing.status == _statusFilter;

              return matchesSearch && matchesCategory && matchesStatus;
            }).toList();

            final hasData =
                snapshot.connectionState == ConnectionState.done &&
                !snapshot.hasError;

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: VwSpacing.page,
              children: [
                const PageHeader(
                  title: 'My Listings',
                  subtitle:
                      'Manage your waste listings, track available quantities, '
                      'and keep your inventory up to date.',
                ),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: _openNewListing,
                  icon: const Icon(Icons.add),
                  label: const Text('New listing'),
                ),

                FutureBuilder<bool>(
                  future: _adminFuture,
                  builder: (context, adminSnapshot) {
                    if (adminSnapshot.connectionState != ConnectionState.done ||
                        adminSnapshot.data != true) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: OutlinedButton.icon(
                        onPressed: _openCategories,
                        icon: const Icon(Icons.category_outlined),
                        label: const Text('Manage categories'),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                LabeledField(
                  label: 'Search',
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search material',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _search = value;
                      });
                    },
                  ),
                ),
                if (hasData) ...[
                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: LabeledField(
                          label: 'Material',
                          child: DropdownButtonFormField<int>(
                            key: ValueKey('category-$selectedCategory'),
                            initialValue: selectedCategory,
                            isExpanded: true,
                            items: [
                              const DropdownMenuItem<int>(
                                value: 0,
                                child: Text('All materials'),
                              ),
                              for (final category in categoryEntries)
                                DropdownMenuItem<int>(
                                  value: category.key,
                                  child: Text(
                                    category.value,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _categoryFilter = value ?? 0;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: LabeledField(
                          label: 'Status',
                          child: DropdownButtonFormField<String>(
                            key: ValueKey('status-$_statusFilter'),
                            initialValue: _statusFilter,
                            isExpanded: true,
                            items: [
                              const DropdownMenuItem<String>(
                                value: '',
                                child: Text('All statuses'),
                              ),
                              for (final status
                                  in WasteListing.statusLabels.entries)
                                DropdownMenuItem<String>(
                                  value: status.key,
                                  child: Text(
                                    status.key == 'available'
                                        ? 'Available'
                                        : status.value,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _statusFilter = value ?? '';
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (selectedCategory != 0 || _statusFilter.isNotEmpty)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _categoryFilter = 0;
                            _statusFilter = '';
                          });
                        },
                        child: const Text('Reset filters'),
                      ),
                    ),
                ],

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
                    message: 'Try another search or change your filters.',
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

  Widget _buildStatusBadge(WasteListing listing) {
    Color background;
    Color foreground;

    switch (listing.status) {
      case 'available':
        background = AppColors.head;
        foreground = AppColors.ink2;
        break;

      case 'reserved':
        background = AppColors.amberTint;
        foreground = AppColors.amber;
        break;

      case 'out_of_stock':
        background = AppColors.dangerTint;
        foreground = AppColors.danger;
        break;

      default:
        background = AppColors.paper;
        foreground = AppColors.muted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        listing.status == 'available' ? 'Available' : listing.statusLabel,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w500,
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

                    const SizedBox(height: 4),

                    Text(
                      listing.categoryName,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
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
                  _buildStatusBadge(listing),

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
