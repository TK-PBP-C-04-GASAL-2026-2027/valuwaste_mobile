import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'package:valuwaste_mobile/core/theme/app_theme.dart';
import 'package:valuwaste_mobile/features/auth/pages/profile_page.dart';
import 'package:valuwaste_mobile/features/discovery/data/discovery_api.dart';
import 'package:valuwaste_mobile/features/discovery/models/saved_store.dart';
import 'package:valuwaste_mobile/features/discovery/pages/market_page.dart';
import 'package:valuwaste_mobile/features/discovery/widgets/market_card.dart';

class _TestCookieRequest extends CookieRequest {
  @override
  Future<void> init() async {}

  @override
  Future<void> persist(String cookies) async {}
}

class _FakeMarketServer {
  final List<Map<String, dynamic>> bookmarks = [];
  final List<Map<String, dynamic>> savedSearches = [];
  int _nextBookmarkId = 100;
  int _nextSearchId = 200;

  static final Map<String, dynamic> _koranListing = {
    'id': 27,
    'category_id': 4,
    'category_name': 'Kertas Campur',
    'title': 'Koran bekas',
    'description': 'Kering, sudah diikat rapi dan dipisah dari sampah lain.',
    'price_per_kg': 1250.0,
    'quantity_kg': 40.0,
    'lot_value': 50000.0,
    'location': 'Depok',
    'status': 'available',
    'available': true,
    'image_url': null,
    'updated_at_display': '07 Dec 2026',
    'seller': {
      'id': 11,
      'name': 'Mas Yudi',
      'location': 'Depok',
      'verified': true,
      'member_since': 'Oct 2026',
      'active_listings_count': 2,
      'active_capacity_kg': 120.0,
    },
    'is_owner': false,
    'is_bookmarked': false,
    'is_new_seller': false,
  };

  static final List<Map<String, dynamic>> _markets = [
    {
      'id': 4,
      'name': 'Kertas Campur',
      'description': 'Koran, HVS, majalah, buku bekas.',
      'available_kg': 227.0,
      'seller_count': 4,
      'listing_count': 3,
      'lowest_price': 1250.0,
      'average_price': 1380.0,
    },
    {
      'id': 6,
      'name': 'Kaca',
      'description': 'Clear and sorted glass bottles.',
      'available_kg': 163.0,
      'seller_count': 4,
      'listing_count': 2,
      'lowest_price': 1600.0,
      'average_price': 1750.0,
    },
  ];

  DiscoveryApi createApi(CookieRequest request) {
    final client = MockClient((req) async {
      final path = req.url.path;

      if (path == '/api/v1/market/markets/' && req.method == 'GET') {
        final q = (req.url.queryParameters['q'] ?? '').toLowerCase();
        final filtered = _markets
            .where((m) => (m['name'] as String).toLowerCase().contains(q))
            .toList();
        return http.Response(
          jsonEncode({
            'count': filtered.length,
            'total_kg': 390.0,
            'total_sellers': 8,
            'results': filtered,
          }),
          200,
        );
      }

      if (path == '/api/v1/market/markets/4/' && req.method == 'GET') {
        return http.Response(
          jsonEncode({
            'id': 4,
            'name': 'Kertas Campur',
            'description': 'Koran, HVS, majalah, buku bekas.',
            'location': '',
            'stats': {
              'available_kg': 227.0,
              'seller_count': 4,
              'lowest_price': 1250.0,
              'lowest_price_kg': 40.0,
              'average_price': 1380.0,
            },
            'tiers': [
              {'price_per_kg': 1250.0, 'available_kg': 40.0, 'seller_count': 1},
              {'price_per_kg': 1400.0, 'available_kg': 175.0, 'seller_count': 3},
              {'price_per_kg': 1450.0, 'available_kg': 12.0, 'seller_count': 1},
            ],
            'quantity': 100.0,
            'estimate': {'lines': [], 'total': 134000.0, 'shortage': 0.0},
            'listing_total': 1,
            'total_all_count': 1,
            'listings': [_koranListing],
            'other_markets': [_markets[1]],
          }),
          200,
        );
      }

      if (path == '/api/v1/market/listings/' && req.method == 'GET') {
        return http.Response(
          jsonEncode({
            'count': 1,
            'results': [_koranListing],
          }),
          200,
        );
      }

      if (path == '/api/v1/market/listings/27/' && req.method == 'GET') {
        return http.Response(
          jsonEncode({
            'listing': _koranListing,
            'is_owner': false,
            'available': true,
            'stock_value': 50000.0,
            'is_bookmarked': bookmarks.any((b) => b['listing_id'] == 27),
            'more_from_seller': [],
            'similar_listings': [],
            'market': _markets[0],
          }),
          200,
        );
      }

      if (path == '/api/v1/market/bookmarks/' && req.method == 'GET') {
        return http.Response(jsonEncode(bookmarks), 200);
      }

      if (path == '/api/v1/market/bookmarks/toggle/' && req.method == 'POST') {
        final payload = jsonDecode(req.body) as Map<String, dynamic>;
        final listingId = payload['listing_id'] as int;
        final existingIdx = bookmarks.indexWhere(
          (b) => b['listing_id'] == listingId,
        );
        if (existingIdx >= 0) {
          bookmarks.removeAt(existingIdx);
          return http.Response(
            jsonEncode({'saved': false, 'listing_id': listingId, 'bookmark': null}),
            200,
          );
        }
        final created = {
          'id': _nextBookmarkId++,
          'listing_id': listingId,
          'note': '',
          'available': true,
          'listing': _koranListing,
        };
        bookmarks.insert(0, created);
        return http.Response(
          jsonEncode({'saved': true, 'listing_id': listingId, 'bookmark': created}),
          201,
        );
      }

      if (path == '/api/v1/market/saved-searches/' && req.method == 'GET') {
        return http.Response(jsonEncode(savedSearches), 200);
      }

      if (path == '/api/v1/market/saved-searches/' && req.method == 'POST') {
        final payload = jsonDecode(req.body) as Map<String, dynamic>;
        final created = {
          'id': _nextSearchId++,
          'name': payload['name'],
          'keyword': payload['keyword'] ?? '',
          'category_id': payload['category'],
          'category_name': null,
          'location': payload['location'] ?? '',
          'max_price': payload['max_price'],
          'min_quantity': payload['min_quantity'],
          'sort': payload['sort'] ?? 'fair',
          'summary': 'All listings',
          'match_count': 1,
        };
        savedSearches.insert(0, created);
        return http.Response(jsonEncode(created), 201);
      }

      return http.Response(jsonEncode({'detail': 'Not found'}), 404);
    });
    return DiscoveryApi(request, client: client);
  }
}

Widget _wrapWithApp(CookieRequest request, Widget child) {
  return Provider<CookieRequest>.value(
    value: request,
    child: MaterialApp(
      theme: AppTheme.light(),
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(0.95),
        ),
        child: widget!,
      ),
      home: child,
    ),
  );
}

void _setTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  late _TestCookieRequest request;
  late _FakeMarketServer server;
  late DiscoveryApi api;

  setUp(() {
    request = _TestCookieRequest();
    server = _FakeMarketServer();
    api = server.createApi(request);
    SavedStore.instance.resetForTest(role: DemoAccount.buyer, api: api);
  });

  testWidgets('MarketPage renders live DRF material cards and buyer tabs', (
    tester,
  ) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(request, MarketPage(api: api)));
    await tester.pumpAndSettle();

    expect(find.text('Community Market'), findsOneWidget);
    expect(find.text('Browse materials'), findsOneWidget);
    expect(find.text('Search listings'), findsOneWidget);
    expect(find.text('Saved items & searches'), findsOneWidget);
    expect(find.text('Kertas Campur'), findsOneWidget);
    expect(find.text('Explore Market'), findsWidgets);
  });

  testWidgets('Seller and Guest do NOT see buyer-only Saved items tab', (
    tester,
  ) async {
    _setTallViewport(tester);
    SavedStore.instance.resetForTest(role: DemoAccount.seller, api: api);
    await tester.pumpWidget(_wrapWithApp(request, MarketPage(api: api)));
    await tester.pumpAndSettle();

    expect(find.text('Browse materials'), findsOneWidget);
    expect(find.text('Search listings'), findsOneWidget);
    expect(find.text('Saved items & searches'), findsNothing);

    await tester.tap(find.text('Search listings'));
    await tester.pumpAndSettle();
    expect(find.text('Save Search'), findsNothing);
    expect(find.byIcon(Icons.bookmark_border), findsNothing);
  });

  testWidgets('MarketPage filters materials via DRF API', (tester) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(request, MarketPage(api: api)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Kaca');
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(MarketCard),
        matching: find.text('Kaca'),
      ),
      findsOneWidget,
    );
    expect(find.text('Kertas Campur'), findsNothing);
  });

  testWidgets('Explore Market loads DRF tiers, calculates cost & respects role', (
    tester,
  ) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(request, MarketPage(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore Market').first);
    await tester.pumpAndSettle();

    expect(find.text('Kertas Campur market'), findsOneWidget);
    expect(find.text('Live Supply & Price Tiers'), findsOneWidget);

    // 100 kg untuk Kertas Campur: 40*1250 + 60*1400 = Rp134.000
    expect(find.text('Rp134.000'), findsOneWidget);
    expect(find.text('Review 100 kg order'), findsOneWidget);

    // Switch role to Seller -> bulk order button disappears
    SavedStore.instance.resetForTest(role: DemoAccount.seller, api: api);
    await tester.pumpAndSettle();
    expect(find.text('Review 100 kg order'), findsNothing);
    expect(
      find.text('Bulk ordering is only available for Company Buyer accounts.'),
      findsOneWidget,
    );
  });

  testWidgets('Search listings tab opens Direct Supplier Catalog & Detail Page', (
    tester,
  ) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(request, MarketPage(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search listings'));
    await tester.pumpAndSettle();

    expect(find.text('Direct Supplier Catalog'), findsOneWidget);
    expect(find.text('Save Search'), findsOneWidget);

    await tester.tap(find.text('Koran bekas').first);
    await tester.pumpAndSettle();

    expect(find.text('Condition & Specifications'), findsOneWidget);
    expect(find.text('Explore Bulk Pooling →'), findsOneWidget);
  });

  testWidgets('Buyer can bookmark listing via DRF and view it in SavedItemsPage', (
    tester,
  ) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(request, MarketPage(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search listings'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bookmark_border).first);
    await tester.pumpAndSettle();

    expect(SavedStore.instance.bookmarks.length, 1);
    expect(server.bookmarks.length, 1);

    await tester.tap(find.text('Saved items & searches'));
    await tester.pumpAndSettle();

    expect(find.text('Bookmarked Listings'), findsOneWidget);
    expect(find.text('1 saved item'), findsOneWidget);
  });
}
