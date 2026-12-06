class WasteListing {
  const WasteListing({
    required this.id,
    required this.sellerId,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    required this.description,
    required this.image,
    required this.quantity,
    required this.pricePerKg,
    required this.pickupLocation,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int sellerId;
  final int categoryId;
  final String categoryName;
  final String title;
  final String description;
  final String? image;
  final double quantity;
  final double pricePerKg;
  final String pickupLocation;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory WasteListing.fromJson(Map<String, dynamic> json) {
    return WasteListing(
      id: json['id'] as int,
      sellerId: json['seller'] as int,
      categoryId: json['category'] as int,
      categoryName: json['category_name'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      image: json['image'] as String?,
      quantity: double.parse(json['quantity'].toString()),
      pricePerKg: double.parse(json['price_per_kg'].toString()),
      pickupLocation: json['pickup_location'] as String? ?? '',
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  static const Map<String, String> statusLabels = {
    'draft': 'Draft',
    'available': 'Active',
    'reserved': 'Reserved',
    'out_of_stock': 'Out of stock',
    'deactivated': 'Paused',
  };

  String get statusLabel => statusLabels[status] ?? status;

  bool get isAvailable => status == 'available';
}
