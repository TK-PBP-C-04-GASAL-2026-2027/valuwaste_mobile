import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/features/transactions/data/dashboard_summary.dart';
import 'package:valuwaste_mobile/features/transactions/data/order_detail.dart';
import 'package:valuwaste_mobile/features/transactions/data/purchase_order.dart';
import 'package:valuwaste_mobile/features/transactions/data/ready_bundle.dart';
import 'package:valuwaste_mobile/features/transactions/data/transaction_report.dart';

import 'fixtures.dart';

void main() {
  test('OrderDetail.fromJson reads items, steps, events, and actions', () {
    final detail = OrderDetail.fromJson(detailJson());

    expect(detail.order.code, 'RM-1024');
    expect(detail.items, hasLength(2));
    expect(detail.steps.first.current, isTrue);
    expect(detail.events.single.message, contains('Order created'));
    expect(detail.requestedDate, DateTime(2026, 12, 10));
    expect(detail.canCancel, isTrue);
    expect(detail.canPay, isFalse);
  });

  test('asCancelled closes every action and cancels every item', () {
    final cancelled = OrderDetail.fromJson(detailJson()).asCancelled();

    expect(cancelled.order.status, PurchaseOrder.cancelled);
    expect(cancelled.order.statusLabel, 'Cancelled');
    expect(cancelled.items.every((i) => i.status == 'CANCELLED'), isTrue);
    expect(cancelled.canCancel, isFalse);
    expect(cancelled.steps.any((s) => s.current), isFalse);
  });

  test('OrderItem.advanced follows the seller steps', () {
    final item = OrderDetail.fromJson(
      detailJson(nextLabel: 'Confirm order', canReject: true),
    ).items.first;

    final confirmed = item.advanced();
    expect(confirmed.status, 'CONFIRMED');
    expect(confirmed.nextLabel, 'Mark ready for pickup');
    expect(confirmed.canReject, isFalse);
    expect(confirmed.advanced().advanced().nextLabel, isNull);
    expect(item.rejected().statusLabel, 'Cancelled');
  });

  test('DashboardStat formats rupiah, kg, and counts', () {
    final summary = DashboardSummary.fromJson(dashboardJson());

    expect(summary.isBuyer, isTrue);
    expect(summary.stats.map((s) => s.display).toList(), [
      '50 kg',
      'Rp184.400',
      '1',
    ]);
    expect(summary.withoutNotifications().notifications, isEmpty);
  });

  test('CheckoutOptions reads the ready bundles', () {
    final options = CheckoutOptions.fromJson(checkoutJson(bundles: 2));

    expect(options.defaultAddress, 'PT Circular Works, Cikarang');
    expect(options.bundles.map((b) => b.id), [5, 6]);
    expect(options.bundles.first.sellerCount, 2);
  });

  test('TransactionReport.toCsv quotes commas and formulas', () {
    final report = TransactionReport.fromJson(reportJson());
    final lines = report.toCsv().split('\n');

    expect(lines.first, 'Order,Date,Material,Total,Status');
    expect(lines.last, contains('"PET, clear"'));
    expect(
      const TransactionReport(
        title: '',
        period: '',
        headers: ['Note'],
        rows: [
          ['=SUM(A1)'],
        ],
      ).toCsv(),
      "Note\n'=SUM(A1)",
    );
  });

  test('formatRupiah and formatDate', () {
    expect(PurchaseOrder.formatRupiah(1103670), 'Rp1.103.670');
    expect(PurchaseOrder.formatRupiah(500), 'Rp500');
    expect(PurchaseOrder.formatDate(DateTime(2026, 11, 18)), '18 Nov 2026');
    expect(PurchaseOrder.formatDate(null), '-');
  });
}
