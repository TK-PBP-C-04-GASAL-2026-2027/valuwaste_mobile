class PurchaseOrder {
  const PurchaseOrder({
    required this.code,
    required this.title,
    required this.status,
    required this.statusLabel,
    required this.quantityKg,
    required this.total,
    this.createdAt,
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? '';
    return PurchaseOrder(
      code: json['code'] as String? ?? '',
      title: json['title'] as String? ?? '',
      status: status,
      statusLabel:
          json['status_label'] as String? ?? statusLabels[status] ?? status,
      quantityKg: (json['quantity_kg'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(
        json['created_at'] as String? ?? '',
      )?.toLocal(),
    );
  }

  final String code;
  final String title;
  final String status;
  final String statusLabel;
  final double quantityKg;
  final double total;
  final DateTime? createdAt;

  static const String placed = 'PLACED';
  static const String inTransit = 'IN_TRANSIT';
  static const String awaitingPayment = 'AWAITING_PAYMENT';
  static const String completed = 'COMPLETED';
  static const String cancelled = 'CANCELLED';

  /// Label status, sama dengan PurchaseOrder.Status di Django.
  static const Map<String, String> statusLabels = {
    'PLACED': 'Awaiting confirmation',
    'CONFIRMED': 'Seller confirmed',
    'READY': 'Ready for pickup',
    'IN_TRANSIT': 'In transit',
    'AWAITING_PAYMENT': 'Awaiting payment',
    'COMPLETED': 'Completed',
    'CANCELLED': 'Cancelled',
  };

  PurchaseOrder copyWith({String? status, double? quantityKg}) {
    final newStatus = status ?? this.status;
    return PurchaseOrder(
      code: code,
      title: title,
      status: newStatus,
      statusLabel: status == null
          ? statusLabel
          : statusLabels[newStatus] ?? newStatus,
      quantityKg: quantityKg ?? this.quantityKg,
      total: total,
      createdAt: createdAt,
    );
  }

  /// 300 -> "300 kg", 12.5 -> "12.5 kg".
  static String formatKg(double kg) {
    final text = kg == kg.roundToDouble()
        ? kg.toStringAsFixed(0)
        : kg.toStringAsFixed(1);
    return '$text kg';
  }

  /// 1103670 -> "Rp1.103.670".
  static String formatRupiah(double value) {
    final digits = value.round().abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    final sign = value < 0 ? '-' : '';
    return '${sign}Rp$buffer';
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// 2026-11-18 -> "18 Nov 2026".
  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }
}
