import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/core/theme/app_theme.dart';
import 'package:valuwaste_mobile/features/discovery/models/saved_store.dart';
import 'package:valuwaste_mobile/features/discovery/pages/market_page.dart';
import 'package:valuwaste_mobile/features/discovery/widgets/market_card.dart';

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    builder: (context, widget) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(0.95),
      ),
      child: widget!,
    ),
    home: child,
  );
}

void _setTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    SavedStore.instance.isBuyerLoggedIn = true;
    for (final b in List.of(SavedStore.instance.bookmarks)) {
      SavedStore.instance.removeBookmark(b.listing.id);
    }
    for (final s in List.of(SavedStore.instance.savedSearches)) {
      SavedStore.instance.deleteSavedSearch(s.id);
    }
  });

  testWidgets('MarketPage renders header, filters, and material cards',
      (tester) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(const MarketPage()));

    expect(find.text('Community Market'), findsOneWidget);
    expect(find.text('Browse materials'), findsOneWidget);
    expect(find.text('Search listings'), findsOneWidget);
    expect(find.text('Saved items & searches'), findsOneWidget);
    expect(find.text('Kertas Campur'), findsOneWidget);
    expect(find.text('Explore Market'), findsWidgets);
  });

  testWidgets('MarketPage filters materials by search keyword', (tester) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(const MarketPage()));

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

  testWidgets('Explore Market navigates to MarketDetailPage & calculates cost',
      (tester) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(const MarketPage()));

    await tester.tap(find.text('Explore Market').first);
    await tester.pumpAndSettle();

    expect(find.text('Kertas Campur market'), findsOneWidget);
    expect(find.text('Live Supply & Price Tiers'), findsOneWidget);

    // Default 100 kg untuk Kertas Campur: 40*1250 + 60*1400 = Rp134.000
    expect(find.text('Rp134.000'), findsOneWidget);
    expect(find.text('Review 100 kg order'), findsOneWidget);
  });

  testWidgets('Search listings tab opens Direct Supplier Catalog & Detail Page',
      (tester) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(const MarketPage()));

    await tester.tap(find.text('Search listings'));
    await tester.pumpAndSettle();

    expect(find.text('Direct Supplier Catalog'), findsOneWidget);
    expect(find.text('Save Search'), findsOneWidget);

    await tester.tap(find.text('Koran bekas').first);
    await tester.pumpAndSettle();

    expect(find.text('Condition & Specifications'), findsOneWidget);
    expect(find.text('Explore Bulk Pooling →'), findsOneWidget);
  });

  testWidgets('Buyer can bookmark listing and view it in SavedItemsPage',
      (tester) async {
    _setTallViewport(tester);
    await tester.pumpWidget(_wrapWithApp(const MarketPage()));

    await tester.tap(find.text('Search listings'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bookmark_border).first);
    await tester.pumpAndSettle();

    expect(SavedStore.instance.bookmarks.length, 1);

    await tester.tap(find.text('Saved items & searches'));
    await tester.pumpAndSettle();

    expect(find.text('Bookmarked Listings'), findsOneWidget);
    expect(find.text('1 saved item'), findsOneWidget);
  });
}