import 'purchase_order.dart';

/// Bagian pesanan dari satu seller (TransactionOrder di Django).
class OrderItem {
  const OrderItem({
    required this.id,
    required this.seller,
    required this.material,
    required this.quantityKg,
    required this.pricePerKg,
    required this.subtotal,
    required this.status,
    required this.statusLabel,
    this.nextLabel,
    this.canReject = false,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? '';
    return OrderItem(
      id: json['id'] as int? ?? 0,
      seller: json['seller'] as String? ?? '',
      material: json['material'] as String? ?? '',
      quantityKg: (json['quantity_kg'] as num?)?.toDouble() ?? 0,
      pricePerKg: (json['price_per_kg'] as num?)?.toDouble() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      status: status,
      statusLabel:
          json['status_label'] as String? ?? statusLabels[status] ?? status,
      nextLabel: json['next_label'] as String?,
      canReject: json['can_reject'] as bool? ?? false,
    );
  }

  final int id;
  final String seller;
  final String material;
  final double quantityKg;
  final double pricePerKg;
  final double subtotal;
  final String status;
  final String statusLabel;

  /// Teks tombol seller untuk langkah berikutnya, null kalau tidak ada.
  final String? nextLabel;
  final bool canReject;

  static const Map<String, String> statusLabels = {
    'PENDING': 'Awaiting confirmation',
    'CONFIRMED': 'Confirmed',
    'READY': 'Ready for pickup',
    'IN_TRANSIT': 'In transit',
    'RECEIVED': 'Received; awaiting payment',
    'COMPLETED': 'Completed',
    'CANCELLED': 'Cancelled',
  };

  /// Sama dengan SELLER_NEXT dan SELLER_ACTION_LABEL di services.py.
  static const Map<String, String> nextStatus = {
    'PENDING': 'CONFIRMED',
    'CONFIRMED': 'READY',
    'READY': 'IN_TRANSIT',
  };
  static const Map<String, String> actionLabels = {
    'PENDING': 'Confirm order',
    'CONFIRMED': 'Mark ready for pickup',
    'READY': 'Mark dispatched',
  };

  OrderItem _withStatus(String newStatus) => OrderItem(
    id: id,
    seller: seller,
    material: material,
    quantityKg: quantityKg,
    pricePerKg: pricePerKg,
    subtotal: subtotal,
    status: newStatus,
    statusLabel: statusLabels[newStatus] ?? newStatus,
    nextLabel: actionLabels[newStatus],
  );

  /// Tampilan sementara setelah seller menekan tombol langkah berikutnya.
  OrderItem advanced() {
    final next = nextStatus[status];
    return next == null ? this : _withStatus(next);
  }

  /// Tampilan sementara setelah seller menolak.
  OrderItem rejected() => _withStatus('CANCELLED');
}

class TrackingStep {
  const TrackingStep({
    required this.label,
    required this.done,
    required this.current,
  });

  factory TrackingStep.fromJson(Map<String, dynamic> json) => TrackingStep(
    label: json['label'] as String? ?? '',
    done: json['done'] as bool? ?? false,
    current: json['current'] as bool? ?? false,
  );

  final String label;
  final bool done;
  final bool current;
}

class OrderEvent {
  const OrderEvent({required this.message, this.time});

  factory OrderEvent.fromJson(Map<String, dynamic> json) => OrderEvent(
    message: json['message'] as String? ?? '',
    time: DateTime.tryParse(json['time'] as String? ?? '')?.toLocal(),
  );

  final String message;
  final DateTime? time;
}

/// Detail pesanan dari GET orders/<code>/.
class OrderDetail {
  const OrderDetail({
    required this.order,
    required this.buyer,
    required this.deliveryAddress,
    required this.materialTotal,
    required this.deliveryFee,
    required this.platformFee,
    required this.items,
    required this.steps,
    required this.events,
    this.requestedDate,
    this.canCancel = false,
    this.canConfirmReceipt = false,
    this.canPay = false,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String key) {
      final value = json[key];
      if (value is! List) return const [];
      return value.whereType<Map<String, dynamic>>().toList();
    }

    return OrderDetail(
      order: PurchaseOrder.fromJson(json),
      buyer: json['buyer'] as String? ?? '',
      deliveryAddress: json['delivery_address'] as String? ?? '',
      requestedDate: DateTime.tryParse(json['requested_date'] as String? ?? ''),
      materialTotal: (json['material_total'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
      platformFee: (json['platform_fee'] as num?)?.toDouble() ?? 0,
      items: list('items').map(OrderItem.fromJson).toList(),
      steps: list('steps').map(TrackingStep.fromJson).toList(),
      events: list('events').map(OrderEvent.fromJson).toList(),
      canCancel: json['can_cancel'] as bool? ?? false,
      canConfirmReceipt: json['can_confirm_receipt'] as bool? ?? false,
      canPay: json['can_pay'] as bool? ?? false,
    );
  }

  final PurchaseOrder order;
  final String buyer;
  final String deliveryAddress;
  final DateTime? requestedDate;
  final double materialTotal;
  final double deliveryFee;
  final double platformFee;
  final List<OrderItem> items;
  final List<TrackingStep> steps;
  final List<OrderEvent> events;
  final bool canCancel;
  final bool canConfirmReceipt;
  final bool canPay;

  OrderDetail _copy({
    PurchaseOrder? order,
    List<OrderItem>? items,
    List<TrackingStep>? steps,
    bool closed = false,
  }) => OrderDetail(
    order: order ?? this.order,
    buyer: buyer,
    deliveryAddress: deliveryAddress,
    requestedDate: requestedDate,
    materialTotal: materialTotal,
    deliveryFee: deliveryFee,
    platformFee: platformFee,
    items: items ?? this.items,
    steps: steps ?? this.steps,
    events: events,
    // Pesanan yang sudah ditutup tidak punya aksi lagi.
    canCancel: !closed && canCancel,
    canConfirmReceipt: !closed && canConfirmReceipt,
    canPay: !closed && canPay,
  );

  /// Tampilan sementara setelah buyer membatalkan.
  OrderDetail asCancelled() => _copy(
    order: order.copyWith(status: PurchaseOrder.cancelled, quantityKg: 0),
    items: [for (final item in items) item.rejected()],
    steps: [
      for (final step in steps)
        TrackingStep(label: step.label, done: false, current: false),
    ],
    closed: true,
  );

  /// Ganti satu item, misalnya setelah seller memajukan bagiannya.
  OrderDetail withItem(OrderItem changed) => _copy(
    items: [
      for (final item in items) item.id == changed.id ? changed : item,
    ],
  );
}
