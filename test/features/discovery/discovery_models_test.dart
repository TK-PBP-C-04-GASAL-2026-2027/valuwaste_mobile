import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/features/discovery/models/market_item.dart';
import 'package:valuwaste_mobile/features/discovery/models/province_mapper.dart';
import 'package:valuwaste_mobile/features/discovery/models/saved_store.dart';
import 'package:valuwaste_mobile/features/discovery/widgets/price_formatter.dart';

void main() {
  group('formatRupiah', () {
    test('formats numbers with Indonesian thousand separators', () {
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(500), 'Rp500');
      expect(formatRupiah(1250), 'Rp1.250');
      expect(formatRupiah(134000), 'Rp134.000');
      expect(formatRupiah(1500000), 'Rp1.500.000');
    });
  });

  group('province_mapper', () {
    test('allProvinceOptions starts with All Provinces', () {
      expect(allProvinceOptions.first, 'All Provinces');
      expect(allProvinceOptions.contains('DKI Jakarta'), isTrue);
      expect(allProvinceOptions.contains('Jawa Barat'), isTrue);
    });

    test('locationMatchesProvince maps cities to correct provinces', () {
      expect(locationMatchesProvince('Depok', 'All Provinces'), isTrue);
      expect(locationMatchesProvince('Depok', 'Jawa Barat'), isTrue);
      expect(locationMatchesProvince('Tangerang Selatan', 'Banten'), isTrue);
      expect(locationMatchesProvince('Jakarta Selatan', 'DKI Jakarta'), isTrue);
      expect(locationMatchesProvince('Sleman', 'DI Yogyakarta'), isTrue);

      expect(locationMatchesProvince('Depok', 'DKI Jakarta'), isFalse);
      expect(locationMatchesProvince('Surabaya', 'Jawa Barat'), isFalse);
    });
  });

  group('MarketItem & MarketSupplierListing', () {
    const sampleListing = MarketSupplierListing(
      id: 44,
      categoryId: 6,
      categoryName: 'Kaca',
      title: 'Botol kaca bening',
      pricePerKg: 1650,
      quantityKg: 8,
      city: 'Jakarta Selatan',
      sellerName: 'Ibu Sari',
      description: 'Belum dicuci, sudah dipisah.',
    );

    const sampleMarket = MarketItem(
      id: 6,
      name: 'Kaca',
      description: 'Clear glass bottles.',
      totalStockKg: 163,
      sellerCount: 4,
      startingPricePerKg: 1600,
      avgPricePerKg: 1750,
      tiers: [
        PriceTier(pricePerKg: 1600, supplyKg: 78, sellerCount: 2),
        PriceTier(pricePerKg: 1850, supplyKg: 85, sellerCount: 2),
      ],
      listings: [sampleListing],
    );

    test('lotValue calculates pricePerKg * quantityKg accurately', () {
      expect(sampleListing.lotValue, 13200);
    });

    test('hasListingsInProvince checks listings against province mapper', () {
      expect(sampleMarket.hasListingsInProvince('All Provinces'), isTrue);
      expect(sampleMarket.hasListingsInProvince('DKI Jakarta'), isTrue);
      expect(sampleMarket.hasListingsInProvince('Jawa Timur'), isFalse);
    });
  });

  group('SavedStore', () {
    final store = SavedStore.instance;

    const listing = MarketSupplierListing(
      id: 1,
      categoryId: 1,
      categoryName: 'Plastik PET',
      title: 'Gelas plastik PET',
      pricePerKg: 3700,
      quantityKg: 90,
      city: 'Jakarta Selatan',
      sellerName: 'Ibu Sari',
      description: 'Bersih dan siap angkut.',
    );

    setUp(() {
      store.isBuyerLoggedIn = true;
      for (final b in List.of(store.bookmarks)) {
        store.removeBookmark(b.listing.id);
      }
      for (final s in List.of(store.savedSearches)) {
        store.deleteSavedSearch(s.id);
      }
    });

    test('toggleBookmark adds and removes listing', () {
      expect(store.isBookmarked(listing.id), isFalse);

      store.toggleBookmark(listing);
      expect(store.isBookmarked(listing.id), isTrue);
      expect(store.bookmarks.length, 1);

      store.toggleBookmark(listing);
      expect(store.isBookmarked(listing.id), isFalse);
      expect(store.bookmarks, isEmpty);
    });

    test('updateBookmarkNote saves note on bookmarked listing', () {
      store.toggleBookmark(listing);
      store.updateBookmarkNote(listing.id, 'Hubungi minggu depan');
      expect(store.bookmarks.first.note, 'Hubungi minggu depan');
    });

    test('add, rename, and delete SavedSearchAlert', () {
      final alert = SavedSearchAlert(
        id: 'alert-1',
        name: 'PET Jakarta',
        keywords: 'PET',
        province: 'DKI Jakarta',
      );

      store.addSavedSearch(alert);
      expect(store.savedSearches.length, 1);
      expect(store.savedSearches.first.filterSummary, contains('"PET"'));

      store.renameSavedSearch('alert-1', 'PET Murah JKT');
      expect(store.savedSearches.first.name, 'PET Murah JKT');

      store.deleteSavedSearch('alert-1');
      expect(store.savedSearches, isEmpty);
    });
  });
}