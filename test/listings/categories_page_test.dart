import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:valuwaste_mobile/core/network/api_client.dart';
import 'package:valuwaste_mobile/core/widgets/vw_app_bar.dart';
import 'package:valuwaste_mobile/features/listings/data/waste_category.dart';
import 'package:valuwaste_mobile/features/listings/pages/categories_page.dart';

import 'fixtures.dart';
import 'widget_fakes.dart';

Future<void> pumpCategories(
  WidgetTester tester,
  WidgetListingsApi api, {
  bool showMenu = false,
  bool settle = true,
}) async {
  tallScreen(tester);

  await tester.pumpWidget(
    testApp(CategoriesPage(api: api, showMenu: showMenu)),
  );

  if (settle) {
    await tester.pumpAndSettle();
  }
}

Future<void> openCategoryEditor(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Add category'));

  await tester.pumpAndSettle();
}

Future<void> enterCategory(
  WidgetTester tester,
  String name,
  String description,
) async {
  await tester.enterText(fieldByHint('e.g. PET Plastic'), name);

  await tester.enterText(
    fieldByHint('Describe this material category'),
    description,
  );

  await tester.pumpAndSettle();
}

void main() {
  testWidgets('displays category management page', (tester) async {
    await pumpCategories(tester, WidgetListingsApi());

    expect(find.text('Waste Category Management'), findsOneWidget);

    expect(find.text('Category List'), findsOneWidget);
    expect(find.text('1 category'), findsOneWidget);
    expect(find.text('PET Plastic'), findsOneWidget);

    expect(find.text('Recyclable plastic'), findsOneWidget);

    expect(find.text('Add category'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('displays multiple categories and fallback description', (
    tester,
  ) async {
    final api = WidgetListingsApi()
      ..categories = [
        sampleCategory(),
        const WasteCategory(id: 2, name: 'Glass', description: ''),
      ];

    await pumpCategories(tester, api);

    expect(find.text('2 categories'), findsOneWidget);
    expect(find.text('Glass'), findsOneWidget);

    expect(find.text('No description available'), findsOneWidget);
  });

  testWidgets('uses shared app bar in admin mode', (tester) async {
    await pumpCategories(tester, WidgetListingsApi(), showMenu: true);

    expect(find.byType(VwAppBar), findsOneWidget);
  });

  testWidgets('displays loading state', (tester) async {
    final gate = Completer<List<WasteCategory>>();

    final api = WidgetListingsApi()..categoryGate = gate;

    await pumpCategories(tester, api, settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete([sampleCategory()]);

    await tester.pumpAndSettle();

    expect(find.text('PET Plastic'), findsOneWidget);
  });

  testWidgets('displays empty category state', (tester) async {
    final api = WidgetListingsApi()..categories = [];

    await pumpCategories(tester, api);

    expect(find.text('No categories yet'), findsOneWidget);

    expect(find.text('Create a category to get started.'), findsOneWidget);
  });

  testWidgets('displays API error and retries', (tester) async {
    final api = WidgetListingsApi()
      ..fetchError = const ApiException('Category loading failed.');

    await pumpCategories(tester, api);

    expect(find.text("Couldn't load categories"), findsOneWidget);

    expect(find.text('Category loading failed.'), findsOneWidget);

    api.fetchError = null;

    await tapText(tester, 'Try again');

    expect(find.text('PET Plastic'), findsOneWidget);
    expect(api.fetchCount, 2);
  });

  testWidgets('opens and cancels category editor', (tester) async {
    final api = WidgetListingsApi();

    await pumpCategories(tester, api);

    await openCategoryEditor(tester);

    expect(find.text('New category'), findsOneWidget);

    expect(find.text('Category name'), findsOneWidget);

    expect(find.text('Description (optional)'), findsOneWidget);

    await tapText(tester, 'Cancel');

    expect(find.byType(AlertDialog), findsNothing);
    expect(api.categories, hasLength(1));
  });

  testWidgets('validates empty category name', (tester) async {
    final api = WidgetListingsApi();

    await pumpCategories(tester, api);
    await openCategoryEditor(tester);

    await tapText(tester, 'Create category');

    expect(find.text('Category name is required.'), findsOneWidget);

    expect(api.categories, hasLength(1));
  });

  testWidgets('creates a category and refreshes the list', (tester) async {
    final api = WidgetListingsApi();

    await pumpCategories(tester, api);
    await openCategoryEditor(tester);

    await enterCategory(tester, '  Glass  ', '  Recyclable glass  ');

    await tapText(tester, 'Create category');

    expect(api.categories, hasLength(2));
    expect(api.categories.last.name, 'Glass');

    expect(api.categories.last.description, 'Recyclable glass');

    expect(find.text('Glass'), findsOneWidget);
    expect(find.text('2 categories'), findsOneWidget);

    expect(find.text('Category created successfully.'), findsOneWidget);

    expect(api.fetchCount, 2);
  });

  testWidgets('creates category without optional description', (tester) async {
    final api = WidgetListingsApi();

    await pumpCategories(tester, api);
    await openCategoryEditor(tester);

    await enterCategory(tester, 'Paper', '');

    await tapText(tester, 'Create category');

    expect(api.categories.last.name, 'Paper');
    expect(api.categories.last.description, '');

    expect(find.text('No description available'), findsOneWidget);
  });

  testWidgets('opens edit dialog with existing values', (tester) async {
    await pumpCategories(tester, WidgetListingsApi());

    await tapText(tester, 'Edit');

    expect(find.text('Edit category'), findsOneWidget);

    final name = tester.widget<TextField>(fieldByHint('e.g. PET Plastic'));

    final description = tester.widget<TextField>(
      fieldByHint('Describe this material category'),
    );

    expect(name.controller!.text, 'PET Plastic');

    expect(description.controller!.text, 'Recyclable plastic');

    expect(find.text('Save changes'), findsOneWidget);
  });

  testWidgets('updates category and reloads the list', (tester) async {
    final api = WidgetListingsApi();

    await pumpCategories(tester, api);

    await tapText(tester, 'Edit');

    await enterCategory(tester, 'Updated Plastic', 'Updated description');

    await tapText(tester, 'Save changes');

    expect(api.categories.single.id, 1);
    expect(api.categories.single.name, 'Updated Plastic');

    expect(find.text('Updated Plastic'), findsOneWidget);
    expect(find.text('PET Plastic'), findsNothing);

    expect(find.text('Category updated successfully.'), findsOneWidget);
  });

  testWidgets('cancels category deletion', (tester) async {
    final api = WidgetListingsApi();

    await pumpCategories(tester, api);

    await tapText(tester, 'Delete');

    expect(find.text('Delete category?'), findsOneWidget);

    await tapText(tester, 'Cancel');

    expect(api.categories, hasLength(1));
    expect(api.deletedCategoryId, isNull);

    expect(find.text('PET Plastic'), findsOneWidget);
  });

  testWidgets('deletes category after confirmation', (tester) async {
    final api = WidgetListingsApi();

    await pumpCategories(tester, api);

    await tapText(tester, 'Delete');

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));

    await tester.pumpAndSettle();

    expect(api.deletedCategoryId, 1);
    expect(api.categories, isEmpty);

    expect(find.text('PET Plastic'), findsNothing);
    expect(find.text('No categories yet'), findsOneWidget);

    expect(find.text('Category deleted successfully.'), findsOneWidget);
  });

  testWidgets('handles category creation error', (tester) async {
    final api = WidgetListingsApi()..mutationError = testMutationError;

    await pumpCategories(tester, api);

    await openCategoryEditor(tester);

    await enterCategory(tester, 'Glass', 'Glass waste');

    await tapText(tester, 'Create category');

    expect(api.categories, hasLength(1));

    expect(find.text('Operation failed.'), findsOneWidget);

    expect(find.text('Add category'), findsOneWidget);
  });

  testWidgets('handles deletion error for a category in use', (tester) async {
    final api = WidgetListingsApi()
      ..mutationError = const ApiException(
        'Category is used by existing listings.',
      );

    await pumpCategories(tester, api);

    await tapText(tester, 'Delete');

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));

    await tester.pumpAndSettle();

    expect(api.categories, hasLength(1));
    expect(find.text('PET Plastic'), findsOneWidget);

    expect(find.text('Category is used by existing listings.'), findsOneWidget);
  });

  testWidgets('disables actions during a pending mutation', (tester) async {
    final gate = Completer<void>();

    final api = WidgetListingsApi()..mutationGate = gate;

    await pumpCategories(tester, api);
    await openCategoryEditor(tester);

    await enterCategory(tester, 'Glass', 'Glass waste');

    await tester.tap(find.text('Create category'));

    // Jangan pumpAndSettle selama progress indicator aktif.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    final addButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Add category'),
    );

    expect(addButton.onPressed, isNull);

    final editButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Edit'),
    );

    expect(editButton.onPressed, isNull);

    final deleteButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Delete'),
    );

    expect(deleteButton.onPressed, isNull);

    gate.complete();

    await tester.pumpAndSettle();

    expect(find.text('Glass'), findsOneWidget);

    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('refresh reloads category data', (tester) async {
    final api = WidgetListingsApi();

    await pumpCategories(tester, api);

    api.categories = [
      const WasteCategory(
        id: 2,
        name: 'Paper',
        description: 'Recyclable paper',
      ),
    ];

    final indicator = tester.state<RefreshIndicatorState>(
      find.byType(RefreshIndicator),
    );

    final future = indicator.show();

    await tester.pumpAndSettle();
    await future;

    expect(find.text('Paper'), findsOneWidget);
    expect(find.text('PET Plastic'), findsNothing);
    expect(api.fetchCount, 2);
  });
}
