import 'waste_request.dart';

enum SupplyStrategy {
  cheapest('CHEAPEST', 'Lowest price first'),
  fewestSellers('FEWEST_SELLERS', 'Fewest sellers');

  const SupplyStrategy(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static SupplyStrategy fromApi(String? value) => SupplyStrategy.values
      .firstWhere((s) => s.apiValue == value, orElse: () => cheapest);
}

class BundleItem {
  const BundleItem({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.sellerId,
    required this.sellerName,
    required this.location,
    required this.quantityKg,
    required this.pricePerKg,
  });

  factory BundleItem.fromJson(Map<String, dynamic> json) => BundleItem(
    id: json['id'] as int,
    listingId: json['listing_id'] as int?,
    listingTitle: json['listing_title'] as String? ?? '',
    sellerId: json['seller_id'] as int?,
    sellerName: json['seller_name'] as String?,
    location: json['location'] as String?,
    quantityKg: parseDecimal(json['quantity_kg']),
    pricePerKg: parseDecimal(json['price_per_kg']),
  );

  final int id;
  final int? listingId;
  final String listingTitle;
  final int? sellerId;
  final String? sellerName;
  final String? location;
  final double quantityKg;
  final double pricePerKg;

  double get subtotal => quantityKg * pricePerKg;

  BundleItem withQuantity(double kg) => BundleItem(
    id: id,
    listingId: listingId,
    listingTitle: listingTitle,
    sellerId: sellerId,
    sellerName: sellerName,
    location: location,
    quantityKg: kg,
    pricePerKg: pricePerKg,
  );
}

class Bundle {
  const Bundle({
    required this.id,
    required this.strategy,
    required this.status,
    required this.totalKg,
    required this.remainingKg,
    required this.fulfillmentPercent,
    required this.isFulfilled,
    required this.totalCost,
    required this.sellerCount,
    required this.items,
  });

  static const String statusDraft = 'DRAFT';
  static const String statusReady = 'READY';

  factory Bundle.fromJson(Map<String, dynamic> json) => Bundle(
    id: json['id'] as int,
    strategy: SupplyStrategy.fromApi(json['strategy'] as String?),
    status: json['status'] as String? ?? statusDraft,
    totalKg: parseDecimal(json['total_kg']),
    remainingKg: parseDecimal(json['remaining_kg']),
    fulfillmentPercent: json['fulfillment_percent'] as int? ?? 0,
    isFulfilled: json['is_fulfilled'] as bool? ?? false,
    totalCost: parseDecimal(json['total_cost']),
    sellerCount: json['seller_count'] as int? ?? 0,
    items: [
      for (final item in (json['items'] as List? ?? const []))
        if (item is Map<String, dynamic>) BundleItem.fromJson(item),
    ],
  );

  final int id;
  final SupplyStrategy strategy;
  final String status;
  final double totalKg;
  final double remainingKg;
  final int fulfillmentPercent;
  final bool isFulfilled;
  final double totalCost;
  final int sellerCount;
  final List<BundleItem> items;

  bool get isReady => status == statusReady;

  /// Hitung ulang total untuk optimistic UI.
  Bundle recalculated(List<BundleItem> newItems, double targetKg) {
    var total = 0.0;
    var cost = 0.0;
    final sellers = <Object>{};
    for (final item in newItems) {
      total += item.quantityKg;
      cost += item.subtotal;
      sellers.add(item.sellerId ?? 'item-${item.id}');
    }
    final remaining = total >= targetKg ? 0.0 : targetKg - total;
    final percent = targetKg <= 0
        ? 0
        : ((total / targetKg) * 100).floor().clamp(0, 100).toInt();
    return Bundle(
      id: id,
      strategy: strategy,
      // Bundle yang berubah kembali jadi draf.
      status: statusDraft,
      totalKg: total,
      remainingKg: remaining,
      fulfillmentPercent: percent,
      isFulfilled: remaining == 0,
      totalCost: cost,
      sellerCount: sellers.length,
      items: newItems,
    );
  }
}

class Recommendation {
  const Recommendation({
    required this.listingId,
    required this.title,
    required this.sellerName,
    required this.location,
    required this.suggestedKg,
    required this.availableKg,
    required this.pricePerKg,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) => Recommendation(
    listingId: json['listing_id'] as int,
    title: json['title'] as String? ?? '',
    sellerName: json['seller_name'] as String?,
    location: json['location'] as String?,
    suggestedKg: parseDecimal(json['suggested_kg']),
    availableKg: parseDecimal(json['available_kg']),
    pricePerKg: parseDecimal(json['price_per_kg']),
  );

  final int listingId;
  final String title;
  final String? sellerName;
  final String? location;
  final double suggestedKg;
  final double availableKg;
  final double pricePerKg;
}

class BundleIssue {
  const BundleIssue({
    required this.itemId,
    required this.listingTitle,
    required this.message,
  });

  factory BundleIssue.fromJson(Map<String, dynamic> json) => BundleIssue(
    itemId: json['item_id'] as int,
    listingTitle: json['listing_title'] as String? ?? '',
    message: json['message'] as String? ?? '',
  );

  final int itemId;
  final String listingTitle;
  final String message;
}

class RequestDetail {
  const RequestDetail({
    required this.request,
    required this.bundle,
    required this.recommendations,
    required this.issues,
  });

  factory RequestDetail.fromJson(Map<String, dynamic> json) {
    final bundle = json['bundle'];
    return RequestDetail(
      request: WasteRequest.fromJson(json),
      bundle: bundle is Map<String, dynamic> ? Bundle.fromJson(bundle) : null,
      recommendations: [
        for (final r in (json['recommendations'] as List? ?? const []))
          if (r is Map<String, dynamic>) Recommendation.fromJson(r),
      ],
      issues: [
        for (final i in (json['issues'] as List? ?? const []))
          if (i is Map<String, dynamic>) BundleIssue.fromJson(i),
      ],
    );
  }

  final WasteRequest request;
  final Bundle? bundle;
  final List<Recommendation> recommendations;
  final List<BundleIssue> issues;

  RequestDetail asCancelled() => RequestDetail(
    request: request.copyWith(status: WasteRequest.statusCancelled),
    bundle: null,
    recommendations: const [],
    issues: const [],
  );

  RequestDetail withoutItem(int itemId) {
    final current = bundle;
    if (current == null) return this;
    final items = current.items.where((i) => i.id != itemId).toList();
    return _withBundle(current.recalculated(items, request.targetKg));
  }

  RequestDetail withItemQuantity(int itemId, double kg) {
    final current = bundle;
    if (current == null) return this;
    final items = [
      for (final item in current.items)
        item.id == itemId ? item.withQuantity(kg) : item,
    ];
    return _withBundle(current.recalculated(items, request.targetKg));
  }

  RequestDetail _withBundle(Bundle newBundle) => RequestDetail(
    request: request.copyWith(
      status: WasteRequest.statusOpen,
      fulfilledKg: newBundle.totalKg,
      fulfillmentPercent: newBundle.fulfillmentPercent,
      sellerCount: newBundle.sellerCount,
      totalCost: newBundle.totalCost,
    ),
    bundle: newBundle,
    recommendations: recommendations,
    issues: [
      for (final issue in issues)
        if (newBundle.items.any((item) => item.id == issue.itemId)) issue,
    ],
  );
}

class SupplyPreview {
  const SupplyPreview({
    required this.targetKg,
    required this.fulfilledKg,
    required this.remainingKg,
    required this.fulfillmentPercent,
    required this.totalCost,
    required this.sellerCount,
  });

  factory SupplyPreview.fromJson(Map<String, dynamic> json) => SupplyPreview(
    targetKg: parseDecimal(json['target_kg']),
    fulfilledKg: parseDecimal(json['fulfilled_kg']),
    remainingKg: parseDecimal(json['remaining_kg']),
    fulfillmentPercent: json['fulfillment_percent'] as int? ?? 0,
    totalCost: parseDecimal(json['total_cost']),
    sellerCount: json['seller_count'] as int? ?? 0,
  );

  final double targetKg;
  final double fulfilledKg;
  final double remainingKg;
  final int fulfillmentPercent;
  final double totalCost;
  final int sellerCount;
}
