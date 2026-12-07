import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import 'package:valuwaste_mobile/features/listings/pages/listings_page.dart';
import 'package:valuwaste_mobile/features/listings/pages/listing_form_page.dart';
import 'package:valuwaste_mobile/features/listings/pages/categories_page.dart';

import 'fixtures.dart';
import 'widget_fakes.dart';

Future<void> pumpListings(
  WidgetTester tester,
  WidgetCookieRequest request, {
  bool settle = true,
}) async {
  tallScreen(tester);

  await tester.pumpWidget(
    Provider<CookieRequest>.value(
      value: request,
      child: testApp(const ListingsPage()),
    ),
  );

  if (settle) {
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('shows listings and seller actions', (tester) async {
    final request = WidgetCookieRequest();

    await pumpListings(tester, request);

    expect(find.text('My Listings'), findsOneWidget);
    expect(
      find.text(
        'Manage your waste listings, track available quantities, '
        'and keep your inventory up to date.',
      ),
      findsOneWidget,
    );

    expect(find.textContaining('selling ·'), findsNothing);

    expect(find.text('All materials'), findsOneWidget);
    expect(find.text('Plastic bottles'), findsOneWidget);
    expect(find.text('Depok'), findsOneWidget);
    expect(find.text('100 kg · Rp5.000/kg'), findsOneWidget);

    expect(find.text('New listing'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Manage categories'), findsNothing);
  });

  testWidgets('shows loading before listings arrive', (tester) async {
    final gate = Completer<dynamic>();

    final request = WidgetCookieRequest()..listingGate = gate;

    await pumpListings(tester, request, settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete([listingJson()]);

    await tester.pumpAndSettle();

    expect(find.text('Plastic bottles'), findsOneWidget);
  });

  testWidgets('shows empty listing state', (tester) async {
    final request = WidgetCookieRequest()..listings = [];

    await pumpListings(tester, request);

    expect(find.text('No listings yet'), findsOneWidget);
  });

  testWidgets('shows API error and retries successfully', (tester) async {
    final request = WidgetCookieRequest()
      ..listingError = 'Unable to load listings.';

    await pumpListings(tester, request);

    expect(find.text("Couldn't load your listings"), findsOneWidget);

    expect(find.text('Unable to load listings.'), findsOneWidget);

    request.listingError = null;

    await tapText(tester, 'Try again');

    expect(find.text('Plastic bottles'), findsOneWidget);
    expect(request.listingRequests, 2);
  });

  testWidgets('searches listings by title', (tester) async {
    final request = WidgetCookieRequest()
      ..listings = [
        listingJson(),
        listingJson(
          id: 2,
          title: 'Glass jars',
          categoryId: 2,
          categoryName: 'Glass',
          description: 'Reusable jars',
        ),
      ];

    await pumpListings(tester, request);

    await tester.enterText(fieldByHint('Search material'), 'glass');

    await tester.pumpAndSettle();

    expect(find.text('Glass jars'), findsOneWidget);
    expect(find.text('Plastic bottles'), findsNothing);
  });

  testWidgets('searches listings by description', (tester) async {
    final request = WidgetCookieRequest()
      ..listings = [
        listingJson(description: 'Clean recyclable waste'),
        listingJson(
          id: 2,
          title: 'Glass jars',
          description: 'Reusable containers',
        ),
      ];

    await pumpListings(tester, request);

    await tester.enterText(fieldByHint('Search material'), 'RECYCLABLE');

    await tester.pumpAndSettle();

    expect(find.text('Plastic bottles'), findsOneWidget);
    expect(find.text('Glass jars'), findsNothing);
  });

  testWidgets('searches listings by category name', (tester) async {
    final request = WidgetCookieRequest()
      ..listings = [listingJson(title: 'Bottles', description: 'Clean waste')];

    await pumpListings(tester, request);

    await tester.enterText(fieldByHint('Search material'), 'PET Plastic');

    await tester.pumpAndSettle();

    expect(find.text('Bottles'), findsOneWidget);
  });

  testWidgets('shows no matching listings', (tester) async {
    await pumpListings(tester, WidgetCookieRequest());

    await tester.enterText(
      fieldByHint('Search material'),
      'unavailable material xyz',
    );

    await tester.pumpAndSettle();

    expect(find.text('No matching listings'), findsOneWidget);
  });

  testWidgets('filters category and resets filters', (tester) async {
    final request = WidgetCookieRequest()
      ..categories = [categoryJson(), categoryJson(id: 2, name: 'Glass')]
      ..listings = [
        listingJson(),
        listingJson(
          id: 2,
          categoryId: 2,
          categoryName: 'Glass',
          title: 'Glass jars',
        ),
      ];

    await pumpListings(tester, request);

    await tester.tap(find.byType(DropdownButtonFormField<int>));

    await tester.pumpAndSettle();

    await tapText(tester, 'Glass');

    expect(find.text('Glass jars'), findsOneWidget);
    expect(find.text('Plastic bottles'), findsNothing);

    await tapText(tester, 'Reset filters');

    expect(find.text('Glass jars'), findsOneWidget);
    expect(find.text('Plastic bottles'), findsOneWidget);
  });

  testWidgets('filters listing status', (tester) async {
    final request = WidgetCookieRequest()
      ..listings = [
        listingJson(),
        listingJson(id: 2, title: 'Paused listing', status: 'deactivated'),
      ];

    await pumpListings(tester, request);

    await tester.tap(find.byType(DropdownButtonFormField<String>));

    await tester.pumpAndSettle();

    await tapText(tester, 'Paused');

    expect(find.text('Paused listing'), findsOneWidget);
    expect(find.text('Plastic bottles'), findsNothing);

    await tapText(tester, 'Reset filters');

    expect(find.text('Plastic bottles'), findsOneWidget);
  });

  testWidgets('renders listing statuses and missing location', (tester) async {
    final request = WidgetCookieRequest()
      ..listings = [
        listingJson(),
        listingJson(id: 2, title: 'Reserved material', status: 'reserved'),
        listingJson(id: 3, title: 'Sold out material', status: 'out_of_stock'),
        listingJson(
          id: 4,
          title: 'Draft material',
          status: 'draft',
          location: null,
          quantity: '12.50',
        ),
      ];

    await pumpListings(tester, request);

    expect(find.text('Available'), findsWidgets);
    expect(find.text('Reserved'), findsWidgets);
    expect(find.text('Out of stock'), findsWidgets);
    expect(find.text('Draft'), findsWidgets);

    expect(find.text('Location not specified'), findsOneWidget);

    expect(find.text('12,5 kg · Rp5.000/kg'), findsOneWidget);
  });

  testWidgets('opens create form with profile address', (tester) async {
    final request = WidgetCookieRequest()..address = 'Jakarta Selatan';

    await pumpListings(tester, request);

    await tapText(tester, 'New listing');

    expect(find.byType(ListingFormPage), findsOneWidget);
    expect(find.text('List your materials'), findsOneWidget);

    final locationField = tester.widget<TextField>(
      fieldByHint('Enter pickup address'),
    );

    expect(locationField.controller!.text, 'Jakarta Selatan');

    await tapText(tester, 'Cancel');

    expect(find.byType(ListingsPage), findsOneWidget);
  });

  testWidgets('prevents creation when categories are empty', (tester) async {
    final request = WidgetCookieRequest()..categories = [];

    await pumpListings(tester, request);

    await tapText(tester, 'New listing');

    expect(find.text('No categories available.'), findsOneWidget);

    expect(find.byType(ListingFormPage), findsNothing);
  });

  testWidgets('handles category loading error on create', (tester) async {
    final request = WidgetCookieRequest()
      ..categoryError = 'Category request failed.';

    await pumpListings(tester, request);

    await tapText(tester, 'New listing');

    expect(find.text('Category request failed.'), findsOneWidget);
  });

  testWidgets('reloads listings after create route succeeds', (tester) async {
    final request = WidgetCookieRequest();

    await pumpListings(tester, request);

    await tapText(tester, 'New listing');

    request.listings.add(listingJson(id: 2, title: 'New material'));

    final context = tester.element(find.byType(ListingFormPage));

    Navigator.of(context).pop(true);

    await tester.pumpAndSettle();

    expect(find.text('New material'), findsOneWidget);

    expect(find.text('Listing created successfully.'), findsOneWidget);
  });

  testWidgets('opens edit form with existing listing', (tester) async {
    await pumpListings(tester, WidgetCookieRequest());

    await tapText(tester, 'Edit');

    expect(find.text('Edit listing'), findsOneWidget);

    final title = tester.widget<TextField>(fieldByHint('e.g. PET plastic'));

    expect(title.controller!.text, 'Plastic bottles');
  });

  testWidgets('reloads listings after edit route succeeds', (tester) async {
    final request = WidgetCookieRequest();

    await pumpListings(tester, request);

    await tapText(tester, 'Edit');

    request.listings = [listingJson(title: 'Updated material')];

    final context = tester.element(find.byType(ListingFormPage));

    Navigator.of(context).pop(true);

    await tester.pumpAndSettle();

    expect(find.text('Updated material'), findsOneWidget);

    expect(find.text('Listing updated successfully.'), findsOneWidget);
  });

  testWidgets('handles category error when editing', (tester) async {
    final request = WidgetCookieRequest()
      ..categoryError = 'Cannot edit listing.';

    await pumpListings(tester, request);

    await tapText(tester, 'Edit');

    expect(find.text('Cannot edit listing.'), findsOneWidget);
  });

  testWidgets('cancels listing deletion', (tester) async {
    await pumpListings(tester, WidgetCookieRequest());

    await tapText(tester, 'Delete');

    expect(find.text('Delete listing?'), findsOneWidget);

    await tapText(tester, 'Cancel');

    expect(find.text('Plastic bottles'), findsOneWidget);
    expect(find.text('Delete listing?'), findsNothing);
  });

  testWidgets('deletes listing and reloads data', (tester) async {
    final request = WidgetCookieRequest();

    await http.runWithClient(
      () async {
        await pumpListings(tester, request);

        await tapText(tester, 'Delete');

        await tester.tap(find.widgetWithText(FilledButton, 'Delete'));

        await tester.pumpAndSettle();

        expect(find.text('No listings yet'), findsOneWidget);

        expect(find.text('Listing deleted successfully.'), findsOneWidget);
      },
      () => MockClient((sent) async {
        expect(sent.method, 'DELETE');

        expect(sent.url.path, '/api/inventory/listings/1/');

        request.listings.clear();

        return http.Response('', 204);
      }),
    );
  });

  testWidgets('handles deletion error without removing data', (tester) async {
    final request = WidgetCookieRequest()..csrfToken = '';

    await pumpListings(tester, request);

    await tapText(tester, 'Delete');

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));

    await tester.pumpAndSettle();

    expect(find.text('Plastic bottles'), findsOneWidget);

    expect(find.textContaining('Missing CSRF token'), findsOneWidget);
  });

  testWidgets('admin can open category management', (tester) async {
    final request = WidgetCookieRequest()..admin = true;

    await pumpListings(tester, request);

    await tapText(tester, 'Manage categories');

    expect(find.byType(CategoriesPage), findsOneWidget);

    expect(find.text('Waste Category Management'), findsOneWidget);

    final context = tester.element(find.byType(CategoriesPage));

    Navigator.of(context).pop();

    await tester.pumpAndSettle();

    expect(find.byType(ListingsPage), findsOneWidget);
    expect(request.listingRequests, 2);
  });

  testWidgets('refresh reloads the listing data', (tester) async {
    final request = WidgetCookieRequest();

    await pumpListings(tester, request);

    request.listings = [listingJson(title: 'Refreshed listing')];

    final indicator = tester.state<RefreshIndicatorState>(
      find.byType(RefreshIndicator),
    );

    final future = indicator.show();

    await tester.pumpAndSettle();
    await future;

    expect(find.text('Refreshed listing'), findsOneWidget);
  });

  testWidgets('shows admin categories even without matching seller listings', (
    tester,
  ) async {
    final request = WidgetCookieRequest()
      ..categories = [
        categoryJson(),
        categoryJson(id: 2, name: 'Glass'),
        categoryJson(id: 3, name: 'Cardboard'),
      ]
      ..listings = [listingJson()];

    await pumpListings(tester, request);

    await tester.tap(find.byType(DropdownButtonFormField<int>));

    await tester.pumpAndSettle();

    expect(find.text('Glass'), findsWidgets);
    expect(find.text('Cardboard'), findsWidgets);

    await tapText(tester, 'Glass');

    expect(find.text('No matching listings'), findsOneWidget);
  });
}
