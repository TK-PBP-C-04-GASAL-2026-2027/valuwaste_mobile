import 'package:valuwaste_mobile/features/listings/data/waste_category.dart';
import 'package:valuwaste_mobile/features/listings/data/waste_listing.dart';

Map<String, dynamic> categoryJson({
  int id = 1,
  String name = 'PET Plastic',
  String? description = 'Recyclable plastic',
}) => {'id': id, 'name': name, 'description': description};

Map<String, dynamic> listingJson({
  int id = 1,
  int categoryId = 1,
  String categoryName = 'PET Plastic',
  String title = 'Plastic bottles',
  String? description = 'Clean plastic bottles',
  String? image,
  Object quantity = '100.00',
  Object price = '5000.00',
  String? location = 'Depok',
  String status = 'available',
}) => {
  'id': id,
  'seller': 10,
  'category': categoryId,
  'category_name': categoryName,
  'title': title,
  'description': description,
  'image': image,
  'quantity': quantity,
  'price_per_kg': price,
  'pickup_location': location,
  'status': status,
  'created_at': '2026-12-01T10:00:00Z',
  'updated_at': '2026-12-02T10:00:00Z',
};

WasteCategory sampleCategory() {
  return WasteCategory.fromJson(categoryJson());
}

WasteListing sampleListing({
  int id = 1,
  String title = 'Plastic bottles',
  String status = 'available',
}) {
  return WasteListing.fromJson(
    listingJson(id: id, title: title, status: status),
  );
}
