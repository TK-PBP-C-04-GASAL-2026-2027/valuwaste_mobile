import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/core/theme/app_theme.dart';
import 'package:valuwaste_mobile/features/aggregation/data/request_detail.dart';
import 'package:valuwaste_mobile/features/aggregation/pages/request_detail_page.dart';
import 'package:valuwaste_mobile/features/aggregation/pages/request_form_page.dart';
import 'package:valuwaste_mobile/features/aggregation/pages/requests_page.dart';

import 'fixtures.dart';

/// Layar tinggi supaya seluruh halaman terlihat tanpa digulir.
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

void main() {
  testWidgets('RequestsPage lists the requests from the API', (tester) async {
    _tallScreen(tester);
    final api = FakeAggregationApi()
      ..requests = [
        wasteRequest(id: 1, title: 'PET flakes'),
        wasteRequest(id: 2, title: 'Cardboard bales', category: 2),
      ];

    await tester.pumpWidget(_app(RequestsPage(api: api)));
    await tester.pump();

    expect(find.text('PET flakes'), findsOneWidget);
    expect(find.text('Cardboard bales'), findsOneWidget);
    expect(find.text('2 requests'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Create request'), findsOneWidget);
  });

  testWidgets('Create form validates before calling the API', (tester) async {
    _tallScreen(tester);
    final api = FakeAggregationApi();

    await tester.pumpWidget(
      _app(RequestFormPage(api: api, categories: api.categories)),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '100'),
      '12.345',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create request'));
    await tester.pump();

    expect(find.text('Choose a material.'), findsOneWidget);
    expect(find.text('Enter a number, up to 2 decimals.'), findsOneWidget);
    expect(api.calls.where((c) => c.startsWith('create')), isEmpty);
  });

  testWidgets('A valid form creates the request and shows a Snackbar', (
    tester,
  ) async {
    _tallScreen(tester);
    final api = FakeAggregationApi()
      ..detail = RequestDetail.fromJson(detailJson());
    RequestDetail? result;

    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await Navigator.of(context).push<RequestDetail>(
                    MaterialPageRoute(
                      builder: (_) => RequestFormPage(
                        api: api,
                        categories: api.categories,
                      ),
                    ),
                  );
                },
                child: const Text('Open form'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open form'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PET Plastic').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '100'), '100');
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    expect(find.textContaining('From 2 sellers'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Create request'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('create:1:100.0:CHEAPEST'));
    expect(result, isNotNull);
    expect(
      find.text('Request created. Seller supply has been combined.'),
      findsOneWidget,
    );
  });

  testWidgets('Detail page removes a seller before the server answers', (
    tester,
  ) async {
    _tallScreen(tester);
    final api = FakeAggregationApi()
      ..detail = RequestDetail.fromJson(detailJson());

    await tester.pumpWidget(_app(RequestDetailPage(api: api, requestId: 1)));
    await tester.pump();
    expect(find.text('Clear PET bottles'), findsOneWidget);
    expect(find.text('Mixed PET bales'), findsOneWidget);

    final server = Completer<RequestDetail>();
    api.pending = server;
    await tester.tap(find.widgetWithText(TextButton, 'Remove').first);
    await tester.pump();

    expect(find.text('Clear PET bottles'), findsNothing);
    expect(find.text('45 / 100 kg'), findsOneWidget);

    server.complete(RequestDetail.fromJson(detailJson()).withoutItem(11));
    await tester.pump();
    await tester.pump();

    expect(api.calls, contains('remove:1:11'));
    expect(
      find.text('Clear PET bottles removed from the bundle.'),
      findsOneWidget,
    );
  });
}
