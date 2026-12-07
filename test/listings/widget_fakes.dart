import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import 'package:valuwaste_mobile/core/network/api_client.dart';
import 'package:valuwaste_mobile/core/theme/app_theme.dart';
import 'package:valuwaste_mobile/features/listings/data/listings_api.dart';
import 'package:valuwaste_mobile/features/listings/data/waste_category.dart';

import 'fixtures.dart';

class WidgetCookieRequest extends CookieRequest {
  List<Map<String, dynamic>> listings = [listingJson()];
  List<Map<String, dynamic>> categories = [categoryJson()];

  bool admin = false;
  String address = 'Depok';
  String? listingError;
  String? categoryError;

  String csrfToken = 'test-token';

  Completer<dynamic>? listingGate;

  int listingRequests = 0;

  @override
  Future<dynamic> get(String url) async {
    final path = Uri.parse(url).path;

    if (path.endsWith('/listings/')) {
      listingRequests++;

      if (listingGate != null) {
        return listingGate!.future;
      }

      if (listingError != null) {
        return {'detail': listingError};
      }

      return List.of(listings);
    }

    if (path.endsWith('/categories/')) {
      if (categoryError != null) {
        return {'detail': categoryError};
      }

      return List.of(categories);
    }

    if (path.endsWith('/mobile-context/')) {
      return {'is_admin': admin, 'address': address, 'csrf_token': csrfToken};
    }

    throw StateError('Unexpected request: $url');
  }
}

class WidgetListingsApi extends ListingsApi {
  WidgetListingsApi() : super(WidgetCookieRequest());

  List<WasteCategory> categories = [sampleCategory()];

  Object? fetchError;
  Object? mutationError;

  Completer<List<WasteCategory>>? categoryGate;
  Completer<void>? mutationGate;

  int fetchCount = 0;
  int createCount = 0;
  int updateCount = 0;

  int? updatedId;
  int? deletedCategoryId;

  Map<String, String>? savedFields;
  XFile? savedImage;

  @override
  Future<List<WasteCategory>> fetchCategories() async {
    fetchCount++;

    if (categoryGate != null) {
      return categoryGate!.future;
    }

    if (fetchError != null) {
      throw fetchError!;
    }

    return List.of(categories);
  }

  Future<void> _checkMutation() async {
    if (mutationGate != null) {
      await mutationGate!.future;
    }

    if (mutationError != null) {
      throw mutationError!;
    }
  }

  @override
  Future<void> createListing(Map<String, String> fields, {XFile? image}) async {
    createCount++;
    savedFields = Map.of(fields);
    savedImage = image;

    await _checkMutation();
  }

  @override
  Future<void> updateListing(
    int id,
    Map<String, String> fields, {
    XFile? image,
  }) async {
    updateCount++;
    updatedId = id;
    savedFields = Map.of(fields);
    savedImage = image;

    await _checkMutation();
  }

  @override
  Future<void> createCategory(String name, String description) async {
    await _checkMutation();

    categories.add(WasteCategory(id: 99, name: name, description: description));
  }

  @override
  Future<void> updateCategory(int id, String name, String description) async {
    await _checkMutation();

    categories = categories.map((category) {
      if (category.id != id) {
        return category;
      }

      return WasteCategory(id: id, name: name, description: description);
    }).toList();
  }

  @override
  Future<void> deleteCategory(int id) async {
    await _checkMutation();

    deletedCategoryId = id;
    categories.removeWhere((category) => category.id == id);
  }
}

void tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.reset);
}

Widget testApp(Widget home) {
  return MaterialApp(theme: AppTheme.light(), home: home);
}

Finder fieldByHint(String hint) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.hintText == hint,
  );
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;

  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

const testMutationError = ApiException('Operation failed.');
