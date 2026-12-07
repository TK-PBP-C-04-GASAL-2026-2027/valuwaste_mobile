class WasteRequest {
  const WasteRequest({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.targetKg,
    required this.maxPricePerKg,
    required this.notes,
    required this.status,
    required this.statusLabel,
    required this.fulfilledKg,
    required this.fulfillmentPercent,
    required this.sellerCount,
    required this.totalCost,
    required this.createdAt,
  });

  static const String statusOpen = 'OPEN';
  static const String statusBundled = 'BUNDLED';
  static const String statusCheckedOut = 'CHECKED_OUT';
  static const String statusCancelled = 'CANCELLED';

  static const Map<String, String> statusLabels = {
    statusOpen: 'Open',
    statusBundled: 'Ready for checkout',
    statusCheckedOut: 'Checked out',
    statusCancelled: 'Cancelled',
  };

  final int id;
  final String title;
  final int categoryId;
  final String categoryName;
  final double targetKg;
  final double? maxPricePerKg;
  final String notes;
  final String status;
  final String statusLabel;
  final double fulfilledKg;
  final int fulfillmentPercent;
  final int sellerCount;
  final double totalCost;
  final DateTime? createdAt;

  factory WasteRequest.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? statusOpen;
    final label = json['status_label'] as String? ?? '';
    return WasteRequest(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      categoryId: json['category'] as int,
      categoryName: json['category_name'] as String? ?? '',
      targetKg: parseDecimal(json['target_quantity_kg']),
      maxPricePerKg: json['max_price_per_kg'] == null
          ? null
          : parseDecimal(json['max_price_per_kg']),
      notes: json['notes'] as String? ?? '',
      status: status,
      statusLabel: label.isNotEmpty ? label : (statusLabels[status] ?? status),
      fulfilledKg: parseDecimal(json['fulfilled_kg']),
      fulfillmentPercent: json['fulfillment_percent'] as int? ?? 0,
      sellerCount: json['seller_count'] as int? ?? 0,
      totalCost: parseDecimal(json['total_cost']),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '')
          ?.toLocal(),
    );
  }

  /// Dipakai untuk optimistic UI.
  WasteRequest copyWith({
    String? status,
    double? fulfilledKg,
    int? fulfillmentPercent,
    int? sellerCount,
    double? totalCost,
  }) {
    final newStatus = status ?? this.status;
    return WasteRequest(
      id: id,
      title: title,
      categoryId: categoryId,
      categoryName: categoryName,
      targetKg: targetKg,
      maxPricePerKg: maxPricePerKg,
      notes: notes,
      status: newStatus,
      statusLabel: status == null
          ? statusLabel
          : (statusLabels[newStatus] ?? newStatus),
      fulfilledKg: fulfilledKg ?? this.fulfilledKg,
      fulfillmentPercent: fulfillmentPercent ?? this.fulfillmentPercent,
      sellerCount: sellerCount ?? this.sellerCount,
      totalCost: totalCost ?? this.totalCost,
      createdAt: createdAt,
    );
  }

  /// Nama kategori dipakai kalau judul kosong.
  String get displayTitle => title.isNotEmpty ? title : categoryName;

  bool get isClosed => status == statusCheckedOut || status == statusCancelled;

  bool get canEdit => status == statusOpen || status == statusBundled;

  double get progress => (fulfillmentPercent / 100).clamp(0.0, 1.0).toDouble();
}

/// Angka dari JSON (string atau number) ke double.
double parseDecimal(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

/// Angka dari form. Koma boleh dipakai, maksimal 2 desimal.
double? parseAmountInput(String text) {
  final value = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,10}(\.\d{1,2})?$').hasMatch(value)) return null;
  return double.tryParse(value);
}

String amountForApi(double value) => value.toStringAsFixed(2);

String formatKg(double kg) {
  if (kg == kg.roundToDouble()) return kg.toStringAsFixed(0);
  return kg
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

String formatRupiah(double amount) {
  final digits = amount.round().abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  final sign = amount < 0 ? '-' : '';
  return 'Rp $sign$buffer';
}

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(DateTime? date) {
  if (date == null) return '-';
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}
