import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/core/theme/app_theme.dart';
import 'package:valuwaste_mobile/features/transactions/data/dashboard_summary.dart';
import 'package:valuwaste_mobile/features/transactions/data/order_detail.dart';
import 'package:valuwaste_mobile/features/transactions/data/transactions_api.dart';
import 'package:valuwaste_mobile/features/transactions/pages/checkout_page.dart';
import 'package:valuwaste_mobile/features/transactions/pages/order_detail_page.dart';
import 'package:valuwaste_mobile/features/transactions/pages/orders_page.dart';
import 'package:valuwaste_mobile/features/transactions/pages/report_page.dart';

import 'fixtures.dart';

/// Layar tinggi supaya seluruh halaman terlihat tanpa digulir.
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

/// Halaman awal dengan tombol yang membuka CheckoutPage.
Widget _checkoutHarness(
  FakeTransactionsApi api,
  void Function(OrderDetail?) onResult,
) {
  return _app(
    Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async {
              final result = await Navigator.of(context).push<OrderDetail>(
                MaterialPageRoute(builder: (_) => CheckoutPage(api: api)),
              );
              onResult(result);
            },
            child: const Text('Open checkout'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('OrdersPage shows the dashboard and the order list', (
    tester,
  ) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi();

    await tester.pumpWidget(_app(OrdersPage(api: api)));
    await tester.pump();

    expect(find.text('#RM-1024'), findsOneWidget);
    expect(find.text('1 order'), findsOneWidget);
    expect(find.text('Volume supplied'), findsOneWidget);
    expect(find.text('Rp184.400'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Check out a bundle'),
      findsOneWidget,
    );
  });

  testWidgets('Sellers do not see the checkout button', (tester) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi()
      ..dashboard = DashboardSummary.fromJson(dashboardJson(role: 'SELLER'));

    await tester.pumpWidget(_app(OrdersPage(api: api)));
    await tester.pump();

    expect(find.text('Check out a bundle'), findsNothing);
    expect(find.text('Generate report'), findsOneWidget);
  });

  testWidgets('Clear removes notifications and shows a Snackbar', (
    tester,
  ) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi();

    await tester.pumpWidget(_app(OrdersPage(api: api)));
    await tester.pump();
    expect(find.textContaining('Clear PET bottles: confirmed.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Clear'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('clear'));
    expect(find.text('No new notifications.'), findsOneWidget);
    expect(find.text('Notifications cleared.'), findsOneWidget);
  });

  testWidgets('Buyer cancels an order after confirming the dialog', (
    tester,
  ) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi();

    await tester.pumpWidget(
      _app(OrderDetailPage(api: api, code: 'RM-1024')),
    );
    await tester.pump();
    expect(find.text('Awaiting confirmation'), findsWidgets);

    api.detail = OrderDetail.fromJson(
      detailJson(status: 'CANCELLED', itemStatus: 'CANCELLED', canCancel: false),
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel order'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this order?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Cancel order'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('cancel:RM-1024'));
    expect(find.text('Order cancelled.'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Cancel order'), findsNothing);
  });

  testWidgets('Seller moves their part to the next step', (tester) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi()
      ..detail = OrderDetail.fromJson(
        detailJson(
          canCancel: false,
          nextLabel: 'Confirm order',
          canReject: true,
        ),
      );

    await tester.pumpWidget(
      _app(OrderDetailPage(api: api, code: 'RM-1024')),
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Confirm order'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('advance:11'));
    expect(find.text('Clear PET bottles: confirmed.'), findsOneWidget);
  });

  testWidgets('Checkout form checks the address before calling the API', (
    tester,
  ) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi();

    await tester.pumpWidget(_app(CheckoutPage(api: api)));
    await tester.pump();
    expect(find.text('PET for December'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.tap(find.widgetWithText(FilledButton, 'Place order'));
    await tester.pump();

    expect(find.text('Enter a delivery address.'), findsOneWidget);
    expect(api.calls.where((c) => c.startsWith('checkout')), isEmpty);
  });

  testWidgets('Checkout shows the field error sent by the server', (
    tester,
  ) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi()
      ..failWith = FieldErrorsException({
        'requested_date': 'Choose tomorrow or a later date.',
      });

    await tester.pumpWidget(_app(CheckoutPage(api: api)));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Place order'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('checkout:5:PT Circular Works, Cikarang'));
    expect(find.text('Choose tomorrow or a later date.'), findsWidgets);
  });

  testWidgets('A valid checkout returns the new order', (tester) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi();
    OrderDetail? result;

    await tester.pumpWidget(_checkoutHarness(api, (value) => result = value));
    await tester.tap(find.text('Open checkout'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Place order'));
    await tester.pumpAndSettle();

    expect(result?.order.code, 'RM-1024');
    expect(
      find.text('Order #RM-1024 placed. Sellers will confirm it first.'),
      findsOneWidget,
    );
  });

  testWidgets('Report page shows the table and the CSV button', (
    tester,
  ) async {
    _tallScreen(tester);
    final api = FakeTransactionsApi();

    await tester.pumpWidget(_app(ReportPage(api: api, status: 'PLACED')));
    await tester.pump();

    expect(api.calls, contains('report::PLACED'));
    expect(find.text('RM-1024'), findsOneWidget);
    expect(find.text('PET, clear'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Copy CSV'), findsOneWidget);
  });
}
