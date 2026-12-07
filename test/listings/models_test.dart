import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/features/listings/data/waste_category.dart';
import 'package:valuwaste_mobile/features/listings/data/waste_listing.dart';

import 'fixtures.dart';

void main() {
  group('WasteCategory', () {
    test('parses all category fields from JSON', () {
      final category = WasteCategory.fromJson(categoryJson());

      expect(category.id, 1);
      expect(category.name, 'PET Plastic');
      expect(category.description, 'Recyclable plastic');
    });

    test('uses empty description when description is null', () {
      final category = WasteCategory.fromJson(categoryJson(description: null));

      expect(category.description, '');
    });

    test('uses empty description when field is missing', () {
      final json = categoryJson()..remove('description');

      final category = WasteCategory.fromJson(json);

      expect(category.description, '');
    });
  });

  group('WasteListing', () {
    test('parses all listing fields from JSON', () {
      final listing = WasteListing.fromJson(
        listingJson(image: '/media/plastic.jpg'),
      );

      expect(listing.id, 1);
      expect(listing.sellerId, 10);
      expect(listing.categoryId, 1);
      expect(listing.categoryName, 'PET Plastic');
      expect(listing.title, 'Plastic bottles');
      expect(listing.description, 'Clean plastic bottles');
      expect(listing.image, '/media/plastic.jpg');
      expect(listing.quantity, 100.0);
      expect(listing.pricePerKg, 5000.0);
      expect(listing.pickupLocation, 'Depok');
      expect(listing.status, 'available');

      expect(listing.createdAt, DateTime.parse('2026-12-01T10:00:00Z'));

      expect(listing.updatedAt, DateTime.parse('2026-12-02T10:00:00Z'));
    });

    test('parses numeric quantity and price', () {
      final listing = WasteListing.fromJson(
        listingJson(quantity: 12.5, price: 2500),
      );

      expect(listing.quantity, 12.5);
      expect(listing.pricePerKg, 2500.0);
    });

    test('handles nullable fields', () {
      final listing = WasteListing.fromJson(
        listingJson(description: null, image: null, location: null),
      );

      expect(listing.description, '');
      expect(listing.image, isNull);
      expect(listing.pickupLocation, '');
    });

    test('handles missing optional fields', () {
      final json = listingJson()
        ..remove('description')
        ..remove('image')
        ..remove('pickup_location');

      final listing = WasteListing.fromJson(json);

      expect(listing.description, '');
      expect(listing.image, isNull);
      expect(listing.pickupLocation, '');
    });

    test('returns correct labels for known statuses', () {
      const labels = {
        'draft': 'Draft',
        'available': 'Active',
        'reserved': 'Reserved',
        'out_of_stock': 'Out of stock',
        'deactivated': 'Paused',
      };

      for (final entry in labels.entries) {
        final listing = sampleListing(status: entry.key);

        expect(listing.statusLabel, entry.value);
      }
    });

    test('returns original status for unknown status', () {
      final listing = sampleListing(status: 'unknown');

      expect(listing.statusLabel, 'unknown');
    });

    test('available listing returns true', () {
      final listing = sampleListing(status: 'available');

      expect(listing.isAvailable, isTrue);
    });

    test('unavailable listings return false', () {
      for (final status in [
        'draft',
        'reserved',
        'out_of_stock',
        'deactivated',
      ]) {
        final listing = sampleListing(status: status);

        expect(listing.isAvailable, isFalse);
      }
    });

    test('rejects invalid quantity', () {
      expect(
        () => WasteListing.fromJson(listingJson(quantity: 'invalid')),
        throwsFormatException,
      );
    });

    test('rejects invalid price', () {
      expect(
        () => WasteListing.fromJson(listingJson(price: 'invalid')),
        throwsFormatException,
      );
    });

    test('rejects invalid date', () {
      final json = listingJson();
      json['created_at'] = 'invalid-date';

      expect(() => WasteListing.fromJson(json), throwsFormatException);
    });
  });
}
