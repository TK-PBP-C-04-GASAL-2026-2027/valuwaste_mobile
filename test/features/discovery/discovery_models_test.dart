import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/features/auth/pages/profile_page.dart';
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

  group('MarketItem, MarketSupplierListing & JSON parsing', () {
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

    test('DiscoverySessionInfo parses roles accurately', () {
      final buyer = DiscoverySessionInfo.fromJson({
        'authenticated': true,
        'role': 'BUYER',
        'user_id': 7,
        'username': 'pt_buyer',
        'display_name': 'PT Buyer',
        'is_blocked': false,
      });
      expect(buyer.authenticated, isTrue);
      expect(buyer.role, DemoAccount.buyer);
      expect(buyer.userId, 7);

      final seller = DiscoverySessionInfo.fromJson({
        'authenticated': true,
        'role': 'SELLER',
      });
      expect(seller.role, DemoAccount.seller);

      final guest = DiscoverySessionInfo.fromJson({
        'authenticated': false,
        'role': null,
      });
      expect(guest.authenticated, isFalse);
      expect(guest.role, isNull);
    });

    test('MarketSupplierListing.fromJson parses API payload', () {
      final parsed = MarketSupplierListing.fromJson({
        'id': 12,
        'category_id': 4,
        'category_name': 'Kertas Campur',
        'title': 'Koran bekas',
        'description': 'Kering rapi',
        'price_per_kg': 1250.0,
        'quantity_kg': 40.0,
        'location': 'Depok',
        'available': true,
        'is_owner': false,
        'is_bookmarked': true,
        'updated_at_display': '07 Dec 2026',
        'seller': {
          'id': 99,
          'name': 'Mas Yudi',
          'location': 'Depok, Jawa Barat',
          'verified': true,
          'member_since': 'Oct 2026',
          'active_listings_count': 3,
          'active_capacity_kg': 180.0,
        },
      });
      expect(parsed.id, 12);
      expect(parsed.sellerId, 99);
      expect(parsed.sellerVerified, isTrue);
      expect(parsed.sellerCapacity, '3 listings, 180 kg in supply');
      expect(parsed.lotValue, 50000);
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
      store.resetForTest(role: DemoAccount.buyer);
    });

    test('toggleBookmark adds and removes listing for buyer', () async {
      expect(store.isBookmarked(listing.id), isFalse);

      await store.toggleBookmark(listing);
      expect(store.isBookmarked(listing.id), isTrue);
      expect(store.bookmarks.length, 1);

      await store.toggleBookmark(listing);
      expect(store.isBookmarked(listing.id), isFalse);
      expect(store.bookmarks, isEmpty);
    });

    test('seller and guest cannot bookmark listings', () async {
      store.resetForTest(role: DemoAccount.seller);
      expect(store.isBuyerLoggedIn, isFalse);
      final saved = await store.toggleBookmark(listing);
      expect(saved, isFalse);
      expect(store.bookmarks, isEmpty);
    });

    test('updateBookmarkNote saves note on bookmarked listing', () async {
      await store.toggleBookmark(listing);
      await store.updateBookmarkNote(listing.id, 'Hubungi minggu depan');
      expect(store.bookmarks.first.note, 'Hubungi minggu depan');
    });

    test('add, rename, and delete SavedSearchAlert', () async {
      final alert = SavedSearchAlert(
        id: 'alert-1',
        name: 'PET Jakarta',
        keywords: 'PET',
        province: 'DKI Jakarta',
      );

      await store.addSavedSearch(alert);
      expect(store.savedSearches.length, 1);
      expect(store.savedSearches.first.filterSummary, contains('"PET"'));

      await store.renameSavedSearch('alert-1', 'PET Murah JKT');
      expect(store.savedSearches.first.name, 'PET Murah JKT');

      await store.deleteSavedSearch('alert-1');
      expect(store.savedSearches, isEmpty);
    });
  });
}
