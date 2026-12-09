import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import 'package:valuwaste_mobile/app.dart';
import 'package:valuwaste_mobile/features/auth/pages/profile_page.dart';
import 'package:valuwaste_mobile/features/discovery/data/discovery_api.dart';
import 'package:valuwaste_mobile/features/discovery/models/saved_store.dart';

class _TestCookieRequest extends CookieRequest {
  @override
  Future<void> init() async {}

  @override
  Future<void> persist(String cookies) async {}
}

DiscoveryApi _mockDiscoveryApi(_TestCookieRequest request) {
  final client = MockClient((req) async {
    if (req.url.path.endsWith('/markets/')) {
      return http.Response(
        jsonEncode({'count': 0, 'total_kg': 0, 'total_sellers': 0, 'results': []}),
        200,
      );
    }
    if (req.url.path.endsWith('/bookmarks/') ||
        req.url.path.endsWith('/saved-searches/')) {
      return http.Response(jsonEncode([]), 200);
    }
    return http.Response(
      jsonEncode({
        'authenticated': false,
        'role': null,
        'user_id': null,
        'username': null,
        'display_name': null,
        'is_blocked': false,
      }),
      200,
    );
  });
  return DiscoveryApi(request, client: client);
}

Finder _inBottomNav(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  setUp(() {
    SavedStore.instance.resetForTest();
  });

  testWidgets('Guest bottom navbar and menu only show Market and Profile', (
    tester,
  ) async {
    final req = _TestCookieRequest();
    await tester.pumpWidget(
      ValuWasteApp(
        cookieRequest: req,
        discoveryApi: _mockDiscoveryApi(req),
        hydrateSession: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(_inBottomNav('Market'), findsOneWidget);
    expect(_inBottomNav('Profile'), findsOneWidget);
    expect(_inBottomNav('Listings'), findsNothing);
    expect(_inBottomNav('Orders'), findsNothing);
    expect(_inBottomNav('Transactions'), findsNothing);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(InkWell, 'Community market'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'My listings'), findsNothing);
    expect(find.widgetWithText(InkWell, 'Orders'), findsNothing);
    expect(find.widgetWithText(InkWell, 'Transactions'), findsNothing);
    expect(find.widgetWithText(InkWell, 'Sign out'), findsNothing);

    await tester.tap(find.text('Close ×'));
    await tester.pumpAndSettle();
    expect(find.text('Close ×'), findsNothing);
  });

  testWidgets('Buyer bottom navbar and menu match web buyer access', (
    tester,
  ) async {
    final req = _TestCookieRequest();
    await tester.pumpWidget(
      ValuWasteApp(
        cookieRequest: req,
        discoveryApi: _mockDiscoveryApi(req),
        initialRole: DemoAccount.buyer,
        hydrateSession: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(_inBottomNav('Market'), findsOneWidget);
    expect(_inBottomNav('Orders'), findsOneWidget);
    expect(_inBottomNav('Transactions'), findsOneWidget);
    expect(_inBottomNav('Profile'), findsOneWidget);
    expect(_inBottomNav('Listings'), findsNothing);
    expect(_inBottomNav('Categories'), findsNothing);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(InkWell, 'Community market'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Sign out'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'My listings'), findsNothing);
    expect(find.widgetWithText(InkWell, 'Waste Categories'), findsNothing);
  });

  testWidgets('Seller bottom navbar and menu match web seller access', (
    tester,
  ) async {
    final req = _TestCookieRequest();
    await tester.pumpWidget(
      ValuWasteApp(
        cookieRequest: req,
        discoveryApi: _mockDiscoveryApi(req),
        initialRole: DemoAccount.seller,
        hydrateSession: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(_inBottomNav('Market'), findsOneWidget);
    expect(_inBottomNav('Listings'), findsOneWidget);
    expect(_inBottomNav('Transactions'), findsOneWidget);
    expect(_inBottomNav('Profile'), findsOneWidget);
    expect(_inBottomNav('Orders'), findsNothing);
    expect(_inBottomNav('Categories'), findsNothing);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(InkWell, 'Community market'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'My listings'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Sign out'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Orders'), findsNothing);
  });

  testWidgets('Admin bottom navbar and menu match web admin access', (
    tester,
  ) async {
    final req = _TestCookieRequest();
    await tester.pumpWidget(
      ValuWasteApp(
        cookieRequest: req,
        discoveryApi: _mockDiscoveryApi(req),
        initialRole: DemoAccount.admin,
        hydrateSession: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(_inBottomNav('Market'), findsOneWidget);
    expect(_inBottomNav('Categories'), findsOneWidget);
    expect(_inBottomNav('Transactions'), findsOneWidget);
    expect(_inBottomNav('Profile'), findsOneWidget);
    expect(_inBottomNav('Orders'), findsNothing);
    expect(_inBottomNav('Listings'), findsNothing);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(InkWell, 'Community market'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Waste Categories'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Sign out'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Orders'), findsNothing);
    expect(find.widgetWithText(InkWell, 'My listings'), findsNothing);
  });
}
