import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/features/aggregation/data/request_detail.dart';
import 'package:valuwaste_mobile/features/aggregation/data/waste_request.dart';

import 'fixtures.dart';

void main() {
  group('RequestDetail.fromJson', () {
    test('reads the request, bundle, recommendations and issues', () {
      final detail = RequestDetail.fromJson(detailJson());

      expect(detail.request.id, 1);
      expect(detail.request.maxPricePerKg, 4000);
      expect(detail.bundle!.strategy, SupplyStrategy.cheapest);
      expect(detail.bundle!.items.map((i) => i.id), [11, 12]);
      expect(detail.bundle!.items.first.sellerName, 'Bank Sampah Melati');
      expect(detail.bundle!.items.first.subtotal, 105000);
      expect(detail.bundle!.remainingKg, 25);
      expect(detail.recommendations.single.suggestedKg, 25);
      expect(detail.issues, isEmpty);
    });

    test('accepts a request without a bundle', () {
      final detail = RequestDetail.fromJson({
        ...requestJson(status: 'CANCELLED'),
        'bundle': null,
        'recommendations': [],
        'issues': [],
      });

      expect(detail.bundle, isNull);
      expect(detail.request.canEdit, isFalse);
    });
  });

  group('optimistic copies', () {
    test('withoutItem recalculates totals', () {
      final detail = RequestDetail.fromJson(detailJson()).withoutItem(11);

      expect(detail.bundle!.items.map((i) => i.id), [12]);
      expect(detail.bundle!.totalKg, 45);
      expect(detail.bundle!.remainingKg, 55);
      expect(detail.bundle!.status, Bundle.statusDraft);
      expect(detail.request.fulfillmentPercent, 45);
      expect(detail.request.sellerCount, 1);
      expect(detail.request.totalCost, 135000);
    });

    test('withItemQuantity updates one seller and the totals', () {
      final detail = RequestDetail.fromJson(
        detailJson(),
      ).withItemQuantity(11, 55);

      expect(detail.bundle!.items.first.quantityKg, 55);
      expect(detail.bundle!.totalKg, 100);
      expect(detail.bundle!.isFulfilled, isTrue);
      expect(detail.request.fulfillmentPercent, 100);
    });

    test('asCancelled shows the request as cancelled', () {
      final detail = RequestDetail.fromJson(detailJson()).asCancelled();

      expect(detail.request.status, WasteRequest.statusCancelled);
      expect(detail.request.statusLabel, 'Cancelled');
      expect(detail.bundle, isNull);
      expect(detail.recommendations, isEmpty);
    });
  });

  test('parseAmountInput accepts a comma and at most 2 decimals', () {
    expect(parseAmountInput('100'), 100);
    expect(parseAmountInput(' 12,5 '), 12.5);
    expect(parseAmountInput('0.25'), 0.25);
    expect(parseAmountInput('1.234'), isNull);
    expect(parseAmountInput('abc'), isNull);
    expect(parseAmountInput(''), isNull);
    expect(amountForApi(12.5), '12.50');
  });
}
