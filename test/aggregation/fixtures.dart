import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/features/aggregation/data/aggregation_api.dart';
import 'package:valuwaste_mobile/features/aggregation/data/request_detail.dart';
import 'package:valuwaste_mobile/features/aggregation/data/request_filters.dart';
import 'package:valuwaste_mobile/features/aggregation/data/waste_request.dart';

Map<String, dynamic> requestJson({
  int id = 1,
  String title = 'PET for October',
  int category = 1,
  String categoryName = 'PET Plastic',
  String target = '100.00',
  String fulfilled = '75.00',
  int percent = 75,
  String status = 'OPEN',
}) => {
  'id': id,
  'title': title,
  'category': category,
  'category_name': categoryName,
  'target_quantity_kg': target,
  'max_price_per_kg': '4000.00',
  'notes': '',
  'status': status,
  'status_label': WasteRequest.statusLabels[status],
  'fulfilled_kg': fulfilled,
  'fulfillment_percent': percent,
  'seller_count': 2,
  'total_cost': '240000.00',
  'created_at': '2026-12-01T10:00:00+07:00',
  'updated_at': '2026-12-01T10:00:00+07:00',
};

/// Target 100 kg, dua seller (30 kg dan 45 kg), satu saran seller.
Map<String, dynamic> detailJson() => {
  ...requestJson(),
  'bundle': {
    'id': 5,
    'strategy': 'CHEAPEST',
    'strategy_label': 'Lowest price first',
    'status': 'DRAFT',
    'total_kg': '75.00',
    'remaining_kg': '25.00',
    'fulfillment_percent': 75,
    'is_fulfilled': false,
    'total_cost': '240000.00',
    'seller_count': 2,
    'items': [
      {
        'id': 11,
        'listing_id': 101,
        'listing_title': 'Clear PET bottles',
        'seller_id': 201,
        'seller_name': 'Bank Sampah Melati',
        'location': 'Depok',
        'quantity_kg': '30.00',
        'price_per_kg': '3500.00',
        'subtotal': '105000.00',
      },
      {
        'id': 12,
        'listing_id': 102,
        'listing_title': 'PET flakes washed',
        'seller_id': 202,
        'seller_name': 'Rumah Pilah',
        'location': 'Jakarta Selatan',
        'quantity_kg': '45.00',
        'price_per_kg': '3000.00',
        'subtotal': '135000.00',
      },
    ],
  },
  'recommendations': [
    {
      'listing_id': 103,
      'title': 'Mixed PET bales',
      'seller_id': 203,
      'seller_name': 'Eco Kampung',
      'location': 'Bogor',
      'suggested_kg': '25.00',
      'available_kg': '60.00',
      'price_per_kg': '3200.00',
    },
  ],
  'issues': [],
};

WasteRequest wasteRequest({
  int id = 1,
  String title = 'PET for October',
  int category = 1,
  String categoryName = 'PET Plastic',
}) => WasteRequest.fromJson(
  requestJson(
    id: id,
    title: title,
    category: category,
    categoryName: categoryName,
  ),
);

/// API palsu. Isi [pending] untuk menahan jawaban server.
class FakeAggregationApi extends Fake implements AggregationApi {
  List<WasteRequest> requests = [];
  List<WasteCategory> categories = const [
    WasteCategory(id: 1, name: 'PET Plastic'),
    WasteCategory(id: 2, name: 'Paper'),
  ];
  RequestDetail? detail;
  Completer<RequestDetail>? pending;
  final List<String> calls = [];

  Future<RequestDetail> _answer() {
    final waiting = pending;
    if (waiting != null) return waiting.future;
    return Future.value(detail!);
  }

  @override
  Future<List<WasteRequest>> fetchRequests({
    RequestFilters filters = const RequestFilters(),
  }) async {
    calls.add('list:${filters.query}');
    return requests;
  }

  @override
  Future<List<WasteCategory>> fetchCategories() async => categories;

  @override
  Future<RequestDetail> fetchDetail(int id) async {
    calls.add('detail:$id');
    return detail!;
  }

  @override
  Future<SupplyPreview> preview({
    required int categoryId,
    required double quantityKg,
    double? maxPricePerKg,
    SupplyStrategy strategy = SupplyStrategy.cheapest,
  }) async {
    calls.add('preview:$categoryId:$quantityKg');
    return SupplyPreview(
      targetKg: quantityKg,
      fulfilledKg: 75,
      remainingKg: quantityKg - 75,
      fulfillmentPercent: 75,
      totalCost: 240000,
      sellerCount: 2,
    );
  }

  @override
  Future<RequestDetail> createRequest({
    required String title,
    required int categoryId,
    required double targetKg,
    double? maxPricePerKg,
    String notes = '',
    SupplyStrategy strategy = SupplyStrategy.cheapest,
  }) {
    calls.add('create:$categoryId:$targetKg:${strategy.apiValue}');
    return _answer();
  }

  @override
  Future<RequestDetail> updateRequest(
    int id, {
    required String title,
    required double targetKg,
    double? maxPricePerKg,
    String notes = '',
  }) {
    calls.add('update:$id:$targetKg');
    return _answer();
  }

  @override
  Future<RequestDetail> cancelRequest(int id) {
    calls.add('cancel:$id');
    return _answer();
  }

  @override
  Future<RequestDetail> removeItem(int id, int itemId) {
    calls.add('remove:$id:$itemId');
    return _answer();
  }

  @override
  Future<RequestDetail> updateItemQuantity(
    int id,
    int itemId,
    double quantityKg,
  ) {
    calls.add('quantity:$id:$itemId:$quantityKg');
    return _answer();
  }

  @override
  Future<RequestDetail> addItem(int id, int listingId, double quantityKg) {
    calls.add('add:$id:$listingId:$quantityKg');
    return _answer();
  }

  @override
  Future<RequestDetail> rebuildBundle(int id, SupplyStrategy strategy) {
    calls.add('rebuild:$id:${strategy.apiValue}');
    return _answer();
  }

  @override
  Future<RequestDetail> clearBundle(int id) {
    calls.add('clear:$id');
    return _answer();
  }

  @override
  Future<RequestDetail> confirmBundle(int id) {
    calls.add('confirm:$id');
    return _answer();
  }
}
