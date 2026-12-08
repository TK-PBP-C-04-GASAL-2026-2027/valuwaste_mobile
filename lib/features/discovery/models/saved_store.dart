import 'package:flutter/foundation.dart';

import '../../auth/pages/profile_page.dart';
import '../data/discovery_api.dart';
import 'market_item.dart';
import 'province_mapper.dart';

int? _asNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return double.tryParse(value)?.round();
  return null;
}

class BookmarkedListing {
  final int? bookmarkId;
  final MarketSupplierListing listing;
  final bool available;
  String note;

  BookmarkedListing({
    this.bookmarkId,
    required this.listing,
    this.available = true,
    this.note = '',
  });

  factory BookmarkedListing.fromJson(Map<String, dynamic> json) {
    final rawListing = json['listing'] is Map<String, dynamic>
        ? json['listing'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return BookmarkedListing(
      bookmarkId: _asNullableInt(json['id']),
      listing: MarketSupplierListing.fromJson(rawListing),
      available: json['available'] != false,
      note: (json['note'] as String?) ?? '',
    );
  }
}

class SavedSearchAlert {
  final String id;
  String name;
  final String keywords;
  final int? categoryId;
  final String category;
  final String province;
  final int? minPrice;
  final int? maxPrice;
  final int? minStock;
  final int? maxStock;
  final String sortPrice;
  final String sortStock;
  final String? serverSummary;
  final int? serverMatchCount;

  SavedSearchAlert({
    required this.id,
    required this.name,
    this.keywords = '',
    this.categoryId,
    this.category = 'All Categories',
    this.province = 'All Provinces',
    this.minPrice,
    this.maxPrice,
    this.minStock,
    this.maxStock,
    this.sortPrice = 'Default',
    this.sortStock = 'Default',
    this.serverSummary,
    this.serverMatchCount,
  });

  factory SavedSearchAlert.fromJson(Map<String, dynamic> json) {
    final sort = (json['sort'] as String?) ?? 'fair';
    final location = (json['location'] as String?) ?? '';
    return SavedSearchAlert(
      id: '${json['id'] ?? ''}',
      name: (json['name'] as String?) ?? '',
      keywords: (json['keyword'] as String?) ?? '',
      categoryId: _asNullableInt(json['category_id']),
      category: (json['category_name'] as String?) ?? 'All Categories',
      province: location.isEmpty ? 'All Provinces' : location,
      maxPrice: _asNullableInt(json['max_price']),
      minStock: _asNullableInt(json['min_quantity']),
      sortPrice: sort == 'price' ? 'Lowest Price' : 'Default',
      sortStock: sort == 'stock' ? 'Highest Stock' : 'Default',
      serverSummary: json['summary'] as String?,
      serverMatchCount: _asNullableInt(json['match_count']),
    );
  }

  String get filterSummary {
    if (serverSummary != null && serverSummary!.isNotEmpty) {
      return serverSummary!;
    }
    final parts = <String>[];
    if (keywords.isNotEmpty) parts.add('"$keywords"');
    if (category != 'All Categories') parts.add(category);
    if (province != 'All Provinces') parts.add(province);
    if (minPrice != null || maxPrice != null) {
      parts.add('Rp${minPrice ?? 0}-${maxPrice ?? "∞"}');
    }
    if (minStock != null || maxStock != null) {
      parts.add('${minStock ?? 0}-${maxStock ?? "∞"} kg');
    }
    if (sortPrice != 'Default') {
      parts.add(sortPrice.toLowerCase());
    } else if (sortStock != 'Default') {
      parts.add(sortStock.toLowerCase());
    } else {
      parts.add('urutan adil');
    }
    return parts.join(', ');
  }

  int countMatches(List<MarketItem> allMarkets) {
    if (serverMatchCount != null) return serverMatchCount!;
    final all = allMarkets.expand((m) => m.listings);
    return all.where((item) {
      final kw = keywords.toLowerCase();
      final matchesKw = kw.isEmpty ||
          item.title.toLowerCase().contains(kw) ||
          item.categoryName.toLowerCase().contains(kw);
      final matchesCat =
          category == 'All Categories' || item.categoryName == category;
      final matchesProv = locationMatchesProvince(item.city, province);
      final matchesMinPrice = minPrice == null || item.pricePerKg >= minPrice!;
      final matchesMaxPrice = maxPrice == null || item.pricePerKg <= maxPrice!;
      final matchesMinStock = minStock == null || item.quantityKg >= minStock!;
      final matchesMaxStock = maxStock == null || item.quantityKg <= maxStock!;

      return matchesKw &&
          matchesCat &&
          matchesProv &&
          matchesMinPrice &&
          matchesMaxPrice &&
          matchesMinStock &&
          matchesMaxStock;
    }).length;
  }
}

class SavedStore extends ChangeNotifier {
  SavedStore._();
  static final SavedStore instance = SavedStore._();

  DemoAccount? _role;
  int? _userId;
  DiscoveryApi? _api;
  bool _loading = false;
  String? _error;

  final List<BookmarkedListing> _bookmarks = [];
  final List<SavedSearchAlert> _savedSearches = [];

  DemoAccount? get currentRole => _role;
  int? get currentUserId => _userId;
  bool get isAuthenticated => _role != null;
  bool get isBuyerLoggedIn => _role == DemoAccount.buyer;
  bool get isSellerLoggedIn => _role == DemoAccount.seller;
  bool get isAdminLoggedIn => _role == DemoAccount.admin;
  bool get loading => _loading;
  String? get error => _error;

  /// Helper setter primarily for tests; production code should call [syncSession].
  set isBuyerLoggedIn(bool value) {
    _role = value ? DemoAccount.buyer : null;
    if (!value) {
      _bookmarks.clear();
      _savedSearches.clear();
    }
    notifyListeners();
  }

  List<BookmarkedListing> get bookmarks => List.unmodifiable(_bookmarks);
  List<SavedSearchAlert> get savedSearches => List.unmodifiable(_savedSearches);

  void attachApi(DiscoveryApi? api) {
    _api = api;
  }

  void resetForTest({DemoAccount? role, DiscoveryApi? api}) {
    _role = role;
    _userId = null;
    _api = api;
    _loading = false;
    _error = null;
    _bookmarks.clear();
    _savedSearches.clear();
    notifyListeners();
  }

  Future<void> syncSession(
    DemoAccount? role, {
    DiscoveryApi? api,
    int? userId,
  }) async {
    if (api != null) _api = api;
    final changed = _role != role || (userId != null && _userId != userId);
    _role = role;
    _userId = userId;
    _error = null;

    if (role != DemoAccount.buyer) {
      _bookmarks.clear();
      _savedSearches.clear();
      _loading = false;
      notifyListeners();
      return;
    }

    if (changed) {
      _bookmarks.clear();
      _savedSearches.clear();
      notifyListeners();
    }

    if (_api != null) {
      await loadSavedData();
    }
  }

  Future<void> loadSavedData() async {
    if (!isBuyerLoggedIn || _api == null) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait<dynamic>([
        _api!.fetchBookmarks(),
        _api!.fetchSavedSearches(),
      ]);
      if (!isBuyerLoggedIn) return;
      _bookmarks
        ..clear()
        ..addAll(results[0] as List<BookmarkedListing>);
      _savedSearches
        ..clear()
        ..addAll(results[1] as List<SavedSearchAlert>);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  bool isBookmarked(int listingId) {
    return _bookmarks.any((b) => b.listing.id == listingId);
  }

  Future<bool> toggleBookmark(MarketSupplierListing listing) async {
    if (!isBuyerLoggedIn) return false;

    if (_api != null) {
      final res = await _api!.toggleBookmark(listing.id);
      _bookmarks.removeWhere((b) => b.listing.id == listing.id);
      if (res.saved) {
        _bookmarks.insert(
          0,
          res.bookmark ?? BookmarkedListing(listing: listing),
        );
      }
      notifyListeners();
      return res.saved;
    }

    final idx = _bookmarks.indexWhere((b) => b.listing.id == listing.id);
    if (idx >= 0) {
      _bookmarks.removeAt(idx);
      notifyListeners();
      return false;
    } else {
      _bookmarks.insert(0, BookmarkedListing(listing: listing));
      notifyListeners();
      return true;
    }
  }

  Future<void> updateBookmarkNote(int listingId, String note) async {
    if (!isBuyerLoggedIn) return;
    final idx = _bookmarks.indexWhere((b) => b.listing.id == listingId);
    if (idx < 0) return;

    final existing = _bookmarks[idx];
    if (_api != null && existing.bookmarkId != null) {
      final updated = await _api!.updateBookmarkNote(
        existing.bookmarkId!,
        note,
      );
      _bookmarks[idx] = updated;
    } else {
      _bookmarks[idx].note = note;
    }
    notifyListeners();
  }

  Future<void> removeBookmark(int listingId) async {
    final idx = _bookmarks.indexWhere((b) => b.listing.id == listingId);
    if (idx < 0) return;

    final existing = _bookmarks[idx];
    if (_api != null && existing.bookmarkId != null) {
      await _api!.deleteBookmark(existing.bookmarkId!);
    }
    _bookmarks.removeWhere((b) => b.listing.id == listingId);
    notifyListeners();
  }

  Future<SavedSearchAlert> addSavedSearch(SavedSearchAlert alert) async {
    if (_api != null) {
      final created = await _api!.createSavedSearch(
        name: alert.name,
        keyword: alert.keywords,
        categoryId: alert.categoryId,
        province: alert.province,
        maxPrice: alert.maxPrice,
        minStock: alert.minStock,
        sortPrice: alert.sortPrice,
        sortStock: alert.sortStock,
      );
      _savedSearches.insert(0, created);
      notifyListeners();
      return created;
    }

    _savedSearches.insert(0, alert);
    notifyListeners();
    return alert;
  }

  Future<void> renameSavedSearch(String id, String newName) async {
    final idx = _savedSearches.indexWhere((s) => s.id == id);
    if (idx < 0) return;

    final numericId = int.tryParse(id);
    if (_api != null && numericId != null) {
      final updated = await _api!.renameSavedSearch(numericId, newName);
      _savedSearches[idx] = updated;
    } else {
      _savedSearches[idx].name = newName;
    }
    notifyListeners();
  }

  Future<void> deleteSavedSearch(String id) async {
    final numericId = int.tryParse(id);
    if (_api != null && numericId != null) {
      await _api!.deleteSavedSearch(numericId);
    }
    _savedSearches.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}
