import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/features/transactions/data/dashboard_summary.dart';
import 'package:valuwaste_mobile/features/transactions/data/order_detail.dart';
import 'package:valuwaste_mobile/features/transactions/data/purchase_order.dart';
import 'package:valuwaste_mobile/features/transactions/data/ready_bundle.dart';
import 'package:valuwaste_mobile/features/transactions/data/transaction_report.dart';
import 'package:valuwaste_mobile/features/transactions/data/transactions_api.dart';

Map<String, dynamic> orderJson({
  String code = 'RM-1024',
  String title = 'PET plastic',
  String status = 'PLACED',
  double quantityKg = 50,
}) => {
  'code': code,
  'title': title,
  'status': status,
  'status_label': PurchaseOrder.statusLabels[status],
  'quantity_kg': quantityKg,
  'total': 184400.0,
  'created_at': '2026-12-01T10:00:00+07:00',
};

/// Dua seller: 20 kg dan 30 kg, keduanya masih menunggu konfirmasi.
Map<String, dynamic> detailJson({
  String status = 'PLACED',
  String itemStatus = 'PENDING',
  bool canCancel = true,
  bool canConfirmReceipt = false,
  bool canPay = false,
  String? nextLabel,
  bool canReject = false,
}) => {
  ...orderJson(status: status),
  'buyer': 'buyer1',
  'delivery_address': 'PT Circular Works, Cikarang',
  'requested_date': '2026-12-10',
  'material_total': 150000.0,
  'delivery_fee': 34000.0,
  'platform_fee': 4500.0,
  'items': [
    {
      'id': 11,
      'seller': 'seller1',
      'material': 'Clear PET bottles',
      'quantity_kg': 20.0,
      'price_per_kg': 3000.0,
      'subtotal': 60000.0,
      'status': itemStatus,
      'status_label': OrderItem.statusLabels[itemStatus],
      'next_label': nextLabel,
      'can_reject': canReject,
    },
    {
      'id': 12,
      'seller': 'seller2',
      'material': 'PET flakes',
      'quantity_kg': 30.0,
      'price_per_kg': 3000.0,
      'subtotal': 90000.0,
      'status': itemStatus,
      'status_label': OrderItem.statusLabels[itemStatus],
      'next_label': null,
      'can_reject': false,
    },
  ],
  'steps': [
    {'label': 'Awaiting confirmation', 'done': false, 'current': true},
    {'label': 'Seller confirmed', 'done': false, 'current': false},
    {'label': 'Ready for pickup', 'done': false, 'current': false},
    {'label': 'In transit', 'done': false, 'current': false},
    {'label': 'Awaiting payment', 'done': false, 'current': false},
    {'label': 'Completed', 'done': false, 'current': false},
  ],
  'events': [
    {
      'time': '2026-12-01T10:00:00+07:00',
      'message': 'Order created for 50 kg from 2 seller.',
    },
  ],
  'can_cancel': canCancel,
  'can_confirm_receipt': canConfirmReceipt,
  'can_pay': canPay,
};

Map<String, dynamic> dashboardJson({
  String role = 'BUYER',
  String period = 'bulan-ini',
  int notifications = 1,
}) => {
  'role': role,
  'period': period,
  'periods': [
    {'value': 'bulan-ini', 'label': 'This month'},
    {'value': 'semua', 'label': 'All time'},
  ],
  'stats': [
    {'label': 'Volume supplied', 'value': 50.0, 'unit': 'kg'},
    {'label': 'Spend', 'value': 184400.0, 'unit': 'rp'},
    {'label': 'Active orders', 'value': 1.0, 'unit': 'count'},
  ],
  'notifications': [
    for (var i = 0; i < notifications; i++)
      {
        'id': i + 1,
        'order': 'RM-1024',
        'message': 'Clear PET bottles: confirmed.',
        'time': '2026-12-02T09:00:00+07:00',
      },
  ],
  'notification_count': notifications,
};

Map<String, dynamic> checkoutJson({int bundles = 1}) => {
  'default_address': 'PT Circular Works, Cikarang',
  'bundles': [
    for (var i = 0; i < bundles; i++)
      {
        'id': 5 + i,
        'title': 'PET for December',
        'category': 'PET Plastic',
        'quantity_kg': 60.0,
        'seller_count': 2,
        'material_total': 180000.0,
        'delivery_fee': 34000.0,
        'platform_fee': 5400.0,
        'total': 219400.0,
      },
  ],
};

Map<String, dynamic> reportJson() => {
  'title': 'ValuWaste transaction history',
  'period': 'All time',
  'headers': ['Order', 'Date', 'Material', 'Total', 'Status'],
  'rows': [
    ['RM-1024', '01/12/2026', 'PET, clear', '184400', 'Awaiting confirmation'],
  ],
};

/// API palsu untuk test controller dan halaman.
class FakeTransactionsApi extends Fake implements TransactionsApi {
  List<PurchaseOrder> orders = [PurchaseOrder.fromJson(orderJson())];
  OrderDetail detail = OrderDetail.fromJson(detailJson());
  DashboardSummary dashboard = DashboardSummary.fromJson(dashboardJson());
  CheckoutOptions checkout = CheckoutOptions.fromJson(checkoutJson());

  /// Kalau diisi, aksi menunggu sampai test menyelesaikannya.
  Completer<OrderDetail>? pending;

  /// Kalau diisi, aksi gagal dengan error ini.
  Object? failWith;

  final List<String> calls = [];

  Future<OrderDetail> _answer() {
    final error = failWith;
    if (error != null) return Future.error(error);
    final waiting = pending;
    if (waiting != null) return waiting.future;
    return Future.value(detail);
  }

  @override
  Future<List<PurchaseOrder>> fetchOrders({
    String query = '',
    String? status,
  }) async {
    calls.add('list:$query:$status');
    return orders;
  }

  @override
  Future<OrderDetail> fetchDetail(String code) async {
    calls.add('detail:$code');
    return detail;
  }

  @override
  Future<OrderDetail> cancelOrder(String code) {
    calls.add('cancel:$code');
    return _answer();
  }

  @override
  Future<OrderDetail> confirmReceipt(String code) {
    calls.add('receive:$code');
    return _answer();
  }

  @override
  Future<OrderDetail> simulatePayment(String code) {
    calls.add('pay:$code');
    return _answer();
  }

  @override
  Future<OrderDetail> advanceItem(String code, int itemId) {
    calls.add('advance:$itemId');
    return _answer();
  }

  @override
  Future<OrderDetail> rejectItem(String code, int itemId) {
    calls.add('reject:$itemId');
    return _answer();
  }

  @override
  Future<CheckoutOptions> fetchCheckoutOptions() async => checkout;

  @override
  Future<OrderDetail> checkoutBundle(
    int bundleId, {
    required String deliveryAddress,
    DateTime? requestedDate,
    String notes = '',
  }) {
    calls.add('checkout:$bundleId:$deliveryAddress');
    return _answer();
  }

  @override
  Future<DashboardSummary> fetchDashboard({String? period}) async {
    calls.add('dashboard:$period');
    return dashboard;
  }

  @override
  Future<void> clearNotifications() async {
    calls.add('clear');
    final error = failWith;
    if (error != null) throw error;
  }

  @override
  Future<TransactionReport> fetchReport({
    String query = '',
    String? status,
  }) async {
    calls.add('report:$query:$status');
    return TransactionReport.fromJson(reportJson());
  }
}
