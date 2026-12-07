/// Bundle Modul 4 yang sudah ditandai siap checkout.
class ReadyBundle {
  const ReadyBundle({
    required this.id,
    required this.title,
    required this.category,
    required this.quantityKg,
    required this.sellerCount,
    required this.materialTotal,
    required this.deliveryFee,
    required this.platformFee,
    required this.total,
  });

  factory ReadyBundle.fromJson(Map<String, dynamic> json) => ReadyBundle(
    id: json['id'] as int? ?? 0,
    title: json['title'] as String? ?? '',
    category: json['category'] as String? ?? '',
    quantityKg: (json['quantity_kg'] as num?)?.toDouble() ?? 0,
    sellerCount: json['seller_count'] as int? ?? 0,
    materialTotal: (json['material_total'] as num?)?.toDouble() ?? 0,
    deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
    platformFee: (json['platform_fee'] as num?)?.toDouble() ?? 0,
    total: (json['total'] as num?)?.toDouble() ?? 0,
  );

  final int id;
  final String title;
  final String category;
  final double quantityKg;
  final int sellerCount;
  final double materialTotal;
  final double deliveryFee;
  final double platformFee;
  final double total;
}

class CheckoutOptions {
  const CheckoutOptions({required this.defaultAddress, required this.bundles});

  factory CheckoutOptions.fromJson(Map<String, dynamic> json) {
    final bundles = json['bundles'];
    return CheckoutOptions(
      defaultAddress: json['default_address'] as String? ?? '',
      bundles: bundles is List
          ? bundles
                .whereType<Map<String, dynamic>>()
                .map(ReadyBundle.fromJson)
                .toList()
          : const [],
    );
  }

  final String defaultAddress;
  final List<ReadyBundle> bundles;
}
