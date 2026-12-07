import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/core/network/api_client.dart';
import 'package:valuwaste_mobile/features/transactions/data/order_detail.dart';
import 'package:valuwaste_mobile/features/transactions/data/transactions_api.dart';
import 'package:valuwaste_mobile/features/transactions/state/checkout_controller.dart';
import 'package:valuwaste_mobile/features/transactions/state/dashboard_controller.dart';
import 'package:valuwaste_mobile/features/transactions/state/order_detail_controller.dart';
import 'package:valuwaste_mobile/features/transactions/state/orders_controller.dart';

import 'fixtures.dart';

void main() {
  // testWidgets dipakai supaya waktu bisa dimajukan dengan pump().
  testWidgets('OrdersController waits for typing to stop (debounce)', (
    tester,
  ) async {
    final api = FakeTransactionsApi();
    final controller = OrdersController(api);
    addTearDown(controller.dispose);

    controller.search('R');
    controller.search('RM');
    controller.search('RM-1024');
    await tester.pump(const Duration(milliseconds: 399));
    expect(api.calls, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    expect(api.calls, ['list:RM-1024:null']);
    expect(controller.state, LoadState.ready);
    expect(controller.query, 'RM-1024');
  });

  test('OrdersController filters by status and resets', () async {
    final api = FakeTransactionsApi();
    final controller = OrdersController(api);
    await controller.load();

    controller.setStatus('COMPLETED');
    await Future<void>.delayed(Duration.zero);
    expect(api.calls.last, 'list::COMPLETED');

    controller.reset();
    await Future<void>.delayed(Duration.zero);
    expect(controller.status, isNull);
    expect(api.calls.last, 'list::null');
  });

  test('OrderDetailController cancels before the server answers', () async {
    final api = FakeTransactionsApi()..pending = Completer<OrderDetail>();
    final changed = <String>[];
    final controller = OrderDetailController(
      api,
      'RM-1024',
      onChanged: (order) => changed.add(order.status),
    );
    await controller.load();

    final result = controller.cancel();
    expect(controller.detail!.order.status, 'CANCELLED');
    expect(controller.busy, isTrue);

    api.pending!.complete(
      OrderDetail.fromJson(detailJson(status: 'CANCELLED', canCancel: false)),
    );
    expect(await result, isNull);
    expect(controller.busy, isFalse);
    expect(changed.last, 'CANCELLED');
  });

  test('OrderDetailController rolls back when the server refuses', () async {
    final api = FakeTransactionsApi()
      ..detail = OrderDetail.fromJson(
        detailJson(nextLabel: 'Confirm order', canReject: true),
      );
    final controller = OrderDetailController(api, 'RM-1024');
    await controller.load();
    api.failWith = const ApiException('This order cannot advance further.');

    final error = await controller.advance(controller.detail!.items.first);

    expect(error, 'This order cannot advance further.');
    expect(controller.detail!.items.first.status, 'PENDING');
  });

  test('DashboardController clears notifications and restores them on error', () async {
    final api = FakeTransactionsApi();
    final controller = DashboardController(api);
    await controller.load();
    expect(controller.summary!.notifications, hasLength(1));

    api.failWith = const ApiException('Cannot reach the server.');
    final error = await controller.clearNotifications();
    expect(error, 'Cannot reach the server.');
    expect(controller.summary!.notifications, hasLength(1));

    api.failWith = null;
    expect(await controller.clearNotifications(), isNull);
    expect(controller.summary!.notificationCount, 0);
  });

  test('DashboardController sends the chosen period', () async {
    final api = FakeTransactionsApi();
    final controller = DashboardController(api);
    await controller.load();

    await controller.changePeriod('semua');

    expect(api.calls.last, 'dashboard:semua');
  });

  test('CheckoutController keeps server field errors', () async {
    final api = FakeTransactionsApi()
      ..failWith = FieldErrorsException({
        'requested_date': 'Choose tomorrow or a later date.',
      });
    final controller = CheckoutController(api);
    await controller.load();
    expect(controller.selected!.id, 5);

    final error = await controller.submit(deliveryAddress: 'PT Circular Works');

    expect(error, 'Choose tomorrow or a later date.');
    expect(controller.fieldErrors['requested_date'], isNotNull);
    expect(controller.created, isNull);

    controller.clearFieldError('requested_date');
    expect(controller.fieldErrors, isEmpty);
  });
}
