import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Test-only mock untuk platform image picker.
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import 'package:valuwaste_mobile/features/listings/data/waste_listing.dart';
import 'package:valuwaste_mobile/features/listings/pages/listing_form_page.dart';

import 'fixtures.dart';
import 'widget_fakes.dart';

class FakeImagePicker extends ImagePickerPlatform {
  XFile? image;
  Object? error;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    if (error != null) {
      throw error!;
    }

    return image;
  }
}

Future<void> pumpForm(
  WidgetTester tester,
  WidgetListingsApi api, {
  WasteListing? listing,
  String address = 'Depok',
  void Function(bool?)? onResult,
}) async {
  tallScreen(tester);

  await tester.pumpWidget(
    testApp(
      Builder(
        builder: (context) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  final result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => ListingFormPage(
                        api: api,
                        categories: api.categories,
                        listing: listing,
                        defaultAddress: address,
                      ),
                    ),
                  );

                  onResult?.call(result);
                },
                child: const Text('Open form'),
              ),
            ),
          );
        },
      ),
    ),
  );

  await tapText(tester, 'Open form');
}

Future<void> enterField(WidgetTester tester, String hint, String value) async {
  final finder = fieldByHint(hint);

  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

Future<void> fillValidForm(WidgetTester tester) async {
  await enterField(tester, 'e.g. PET plastic', 'Plastic bottles');

  await tester.tap(find.byType(DropdownButtonFormField<int>));

  await tester.pumpAndSettle();

  await tapText(tester, 'PET Plastic');

  await enterField(tester, 'e.g. 140', '100');
  await enterField(tester, 'e.g. 3200', '5000');
  await enterField(tester, 'Enter pickup address', 'Depok');

  await enterField(
    tester,
    'Describe your materials',
    'Clean recyclable bottles',
  );
}

String fieldValue(WidgetTester tester, String hint) {
  return tester.widget<TextField>(fieldByHint(hint)).controller!.text;
}

void main() {
  late FakeImagePicker picker;
  late ImagePickerPlatform originalPicker;

  setUp(() {
    originalPicker = ImagePickerPlatform.instance;
    picker = FakeImagePicker();

    ImagePickerPlatform.instance = picker;
  });

  tearDown(() {
    ImagePickerPlatform.instance = originalPicker;
  });

  testWidgets('create form displays default profile address', (tester) async {
    await pumpForm(tester, WidgetListingsApi(), address: 'Jakarta Selatan');

    expect(find.text('List your materials'), findsOneWidget);

    expect(fieldValue(tester, 'Enter pickup address'), 'Jakarta Selatan');

    expect(find.textContaining('Pre-filled from your profile'), findsOneWidget);

    expect(find.text('Publish listing'), findsOneWidget);
    expect(find.text('YOUR LISTING PREVIEW'), findsOneWidget);
    expect(find.text('Material & quantity'), findsOneWidget);
    expect(
      find.text(
        'Tell buyers what material you have and how much is available.',
      ),
      findsOneWidget,
    );

    expect(find.text('Material type'), findsOneWidget);
    expect(find.text('Listing name'), findsOneWidget);
    expect(find.text('Select material type'), findsOneWidget);

    expect(find.text('Pickup & condition'), findsOneWidget);

    expect(
      find.text('Help buyers understand where and what they are collecting.'),
      findsOneWidget,
    );

    expect(find.text('Material condition/description'), findsOneWidget);

    expect(find.text('Show the material'), findsOneWidget);

    expect(
      find.text('Add a clear photo so buyers know what to expect.'),
      findsOneWidget,
    );

    expect(find.text('Choose photo'), findsOneWidget);
    expect(find.text('JPG or PNG recommended'), findsOneWidget);
  });

  testWidgets('handles an empty profile address', (tester) async {
    await pumpForm(tester, WidgetListingsApi(), address: '');

    expect(fieldValue(tester, 'Enter pickup address'), isEmpty);

    expect(find.text('Not specified'), findsOneWidget);

    expect(find.textContaining('Pre-filled from your profile'), findsNothing);
  });

  testWidgets('edit form loads existing listing values', (tester) async {
    await pumpForm(
      tester,
      WidgetListingsApi(),
      listing: sampleListing(status: 'reserved'),
      address: 'Different profile address',
    );

    expect(find.text('Edit listing'), findsOneWidget);

    expect(fieldValue(tester, 'e.g. PET plastic'), 'Plastic bottles');

    expect(fieldValue(tester, 'e.g. 140'), '100.00');
    expect(fieldValue(tester, 'e.g. 3200'), '5000.00');

    expect(
      fieldValue(tester, 'Describe your materials'),
      'Clean plastic bottles',
    );

    expect(fieldValue(tester, 'Enter pickup address'), 'Depok');

    expect(find.text('Reserved'), findsWidgets);
    expect(find.text('Save changes'), findsOneWidget);
  });

  testWidgets('validates required fields', (tester) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api, address: '');

    await tapText(tester, 'Publish listing');

    expect(find.text('This field is required.'), findsWidgets);

    expect(find.text('Please select a category.'), findsOneWidget);

    expect(find.text('Pickup location is required.'), findsOneWidget);

    expect(api.createCount, 0);
  });

  testWidgets('rejects invalid decimal and non-numeric input', (tester) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api);
    await fillValidForm(tester);

    await enterField(tester, 'e.g. 140', '12.345');
    await enterField(tester, 'e.g. 3200', 'abc');

    await tapText(tester, 'Publish listing');

    expect(
      find.text('Enter a valid number with up to 2 decimals.'),
      findsNWidgets(2),
    );

    expect(api.createCount, 0);
  });

  testWidgets('rejects negative quantity', (tester) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api);
    await fillValidForm(tester);

    await enterField(tester, 'e.g. 140', '-10');

    await tapText(tester, 'Publish listing');

    expect(
      find.text('Enter a valid number with up to 2 decimals.'),
      findsOneWidget,
    );

    expect(api.createCount, 0);
  });

  testWidgets('rejects zero price and available quantity', (tester) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api);
    await fillValidForm(tester);

    await enterField(tester, 'e.g. 140', '0');
    await enterField(tester, 'e.g. 3200', '0');

    await tapText(tester, 'Publish listing');

    expect(find.text('Value must be greater than zero.'), findsNWidgets(2));

    expect(api.createCount, 0);
  });

  testWidgets('rejects numbers exceeding field limits', (tester) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api);
    await fillValidForm(tester);

    await enterField(tester, 'e.g. 140', '123456789');
    await enterField(tester, 'e.g. 3200', '12345678901');

    await tapText(tester, 'Publish listing');

    expect(find.text('The number is too large.'), findsNWidgets(2));

    expect(api.createCount, 0);
  });

  testWidgets('rejects profile address longer than 255 characters', (
    tester,
  ) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api, address: List.filled(256, 'a').join());

    await tapText(tester, 'Publish listing');

    expect(find.text('Please shorten the pickup address.'), findsOneWidget);

    expect(api.createCount, 0);
  });

  testWidgets('updates preview as the user enters data', (tester) async {
    await pumpForm(tester, WidgetListingsApi());

    await enterField(tester, 'e.g. PET plastic', 'Recycled glass');

    await enterField(tester, 'e.g. 140', '12.5');
    await enterField(tester, 'e.g. 3200', '2000');

    expect(find.text('12,5 kg'), findsOneWidget);
    expect(find.text('Rp2.000'), findsOneWidget);
    expect(find.text('Rp25.000'), findsOneWidget);
  });

  testWidgets('creates listing with the correct request fields', (
    tester,
  ) async {
    final api = WidgetListingsApi();
    bool? result;

    await pumpForm(tester, api, onResult: (value) => result = value);

    await fillValidForm(tester);

    await enterField(tester, 'e.g. PET plastic', '  Plastic bottles  ');

    await tapText(tester, 'Publish listing');

    expect(api.createCount, 1);

    expect(api.savedFields, {
      'title': 'Plastic bottles',
      'category': '1',
      'description': 'Clean recyclable bottles',
      'quantity': '100',
      'price_per_kg': '5000',
      'pickup_location': 'Depok',
      'status': 'available',
    });

    expect(result, isTrue);
    expect(find.text('Open form'), findsOneWidget);
  });

  testWidgets('updates an existing listing', (tester) async {
    final api = WidgetListingsApi();
    bool? result;

    await pumpForm(
      tester,
      api,
      listing: sampleListing(id: 5),
      onResult: (value) => result = value,
    );

    await enterField(tester, 'e.g. PET plastic', 'Updated bottles');

    await tapText(tester, 'Save changes');

    expect(api.updateCount, 1);
    expect(api.updatedId, 5);
    expect(api.savedFields!['title'], 'Updated bottles');
    expect(result, isTrue);
  });

  testWidgets('allows zero quantity for a draft listing', (tester) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api);
    await fillValidForm(tester);

    await tester.tap(find.byType(DropdownButtonFormField<String>));

    await tester.pumpAndSettle();

    await tapText(tester, 'Draft');

    await enterField(tester, 'e.g. 140', '0');

    await tapText(tester, 'Publish listing');

    expect(api.createCount, 1);
    expect(api.savedFields!['status'], 'draft');
    expect(api.savedFields!['quantity'], '0');
  });

  testWidgets('displays API error when publishing fails', (tester) async {
    final api = WidgetListingsApi()..mutationError = testMutationError;

    await pumpForm(tester, api);
    await fillValidForm(tester);

    await tapText(tester, 'Publish listing');

    expect(find.text('Operation failed.'), findsOneWidget);
    expect(find.text('Publish listing'), findsOneWidget);
    expect(find.byType(ListingFormPage), findsOneWidget);
  });

  testWidgets('shows publishing state while request is pending', (
    tester,
  ) async {
    final gate = Completer<void>();

    final api = WidgetListingsApi()..mutationGate = gate;

    await pumpForm(tester, api);
    await fillValidForm(tester);

    await tester.tap(find.text('Publish listing'));
    await tester.pump();

    expect(find.text('Publishing...'), findsOneWidget);

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Publishing...'),
    );

    expect(button.onPressed, isNull);

    gate.complete();

    await tester.pumpAndSettle();

    expect(find.text('Open form'), findsOneWidget);
  });

  testWidgets('shows saving state while editing', (tester) async {
    final gate = Completer<void>();

    final api = WidgetListingsApi()..mutationGate = gate;

    await pumpForm(tester, api, listing: sampleListing());

    await tester.tap(find.text('Save changes'));
    await tester.pump();

    expect(find.text('Saving...'), findsOneWidget);

    gate.complete();

    await tester.pumpAndSettle();

    expect(find.text('Open form'), findsOneWidget);
  });

  testWidgets('cancels listing form without saving', (tester) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api);

    await tapText(tester, 'Cancel');

    expect(find.text('Open form'), findsOneWidget);
    expect(api.createCount, 0);
    expect(api.updateCount, 0);
  });

  testWidgets('cancels image selection', (tester) async {
    await pumpForm(tester, WidgetListingsApi());

    picker.image = null;

    await tapText(tester, 'Choose photo');

    expect(find.text('Choose photo'), findsOneWidget);
    expect(find.text('Remove photo'), findsNothing);
  });

  testWidgets('handles image picker failure', (tester) async {
    await pumpForm(tester, WidgetListingsApi());

    picker.error = StateError('Gallery unavailable');

    await tapText(tester, 'Choose photo');

    expect(find.text('Could not select an image.'), findsOneWidget);
  });

  testWidgets('selects and removes a photo', (tester) async {
    await pumpForm(tester, WidgetListingsApi());

    picker.image = XFile.fromData(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1Pe'
        'AAAADElEQVR4nGNgaGAAAAEEAIFw9selAAAAAElFTkSuQmCC',
      ),
      path: 'test.png',
      name: 'test.png',
      mimeType: 'image/png',
    );

    await tapText(tester, 'Choose photo');

    expect(find.text('Change photo'), findsOneWidget);
    expect(find.text('Remove photo'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    await tapText(tester, 'Remove photo');

    expect(find.text('Choose photo'), findsOneWidget);
    expect(find.text('Remove photo'), findsNothing);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('submits selected photo with listing fields', (tester) async {
    final api = WidgetListingsApi();

    await pumpForm(tester, api);
    await fillValidForm(tester);

    picker.image = XFile.fromData(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1Pe'
        'AAAADElEQVR4nGNgaGAAAAEEAIFw9selAAAAAElFTkSuQmCC',
      ),
      path: 'plastic.png',
      name: 'plastic.png',
      mimeType: 'image/png',
    );

    await tapText(tester, 'Choose photo');
    await tapText(tester, 'Publish listing');

    expect(api.createCount, 1);
    expect(api.savedImage, isNotNull);
    expect(api.savedImage!.name, 'plastic.png');
  });
}
