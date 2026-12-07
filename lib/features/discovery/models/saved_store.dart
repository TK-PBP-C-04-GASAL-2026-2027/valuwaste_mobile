import 'package:flutter/foundation.dart';
import 'market_item.dart';
import 'province_mapper.dart';

class BookmarkedListing {
  final MarketSupplierListing listing;
  String note;

  BookmarkedListing({
    required this.listing,
    this.note = '',
  });
}

class SavedSearchAlert {
  final String id;
  String name;
  final String keywords;
  final String category;
  final String province;
  final int? minPrice;
  final int? maxPrice;
  final int? minStock;
  final int? maxStock;
  final String sortPrice;
  final String sortStock;

  SavedSearchAlert({
    required this.id,
    required this.name,
    this.keywords = '',
    this.category = 'All Categories',
    this.province = 'All Provinces',
    this.minPrice,
    this.maxPrice,
    this.minStock,
    this.maxStock,
    this.sortPrice = 'Default',
    this.sortStock = 'Default',
  });

  String get filterSummary {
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

  /// Ubah sesuai session auth buyer saat integrasi backend.
  bool isBuyerLoggedIn = true;

  final List<BookmarkedListing> _bookmarks = [];
  final List<SavedSearchAlert> _savedSearches = [];

  List<BookmarkedListing> get bookmarks => List.unmodifiable(_bookmarks);
  List<SavedSearchAlert> get savedSearches => List.unmodifiable(_savedSearches);

  bool isBookmarked(int listingId) {
    return _bookmarks.any((b) => b.listing.id == listingId);
  }

  void toggleBookmark(MarketSupplierListing listing) {
    final idx = _bookmarks.indexWhere((b) => b.listing.id == listing.id);
    if (idx >= 0) {
      _bookmarks.removeAt(idx);
    } else {
      _bookmarks.insert(0, BookmarkedListing(listing: listing));
    }
    notifyListeners();
  }

  void updateBookmarkNote(int listingId, String note) {
    final idx = _bookmarks.indexWhere((b) => b.listing.id == listingId);
    if (idx >= 0) {
      _bookmarks[idx].note = note;
      notifyListeners();
    }
  }

  void removeBookmark(int listingId) {
    _bookmarks.removeWhere((b) => b.listing.id == listingId);
    notifyListeners();
  }

  void addSavedSearch(SavedSearchAlert alert) {
    _savedSearches.insert(0, alert);
    notifyListeners();
  }

  void renameSavedSearch(String id, String newName) {
    final idx = _savedSearches.indexWhere((s) => s.id == id);
    if (idx >= 0) {
      _savedSearches[idx].name = newName;
      notifyListeners();
    }
  }

  void deleteSavedSearch(String id) {
    _savedSearches.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}