import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../../core/network/api_client.dart';
import 'waste_category.dart';
import 'waste_listing.dart';

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/config/api_config.dart';

import 'client_native.dart' if (dart.library.js_interop) 'client_web.dart';

class ListingsApi {
  const ListingsApi(this._request);

  final CookieRequest _request;

  static const String basePath = '/api/inventory';

  Future<List<WasteListing>> fetchListings({
    String search = '',
    int? categoryId,
    String? status,
  }) async {
    final params = <String, String>{};

    if (search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    if (categoryId != null) {
      params['category'] = categoryId.toString();
    }

    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }

    final query = params.isEmpty
        ? ''
        : '?${Uri(queryParameters: params).query}';

    final body = await getJson(_request, '$basePath/listings/$query');

    return _list(body).map(WasteListing.fromJson).toList();
  }

  Future<List<WasteCategory>> fetchCategories() async {
    final body = await getJson(_request, '$basePath/categories/');

    return _list(body).map(WasteCategory.fromJson).toList();
  }

  Future<Map<String, dynamic>> _getContext() async {
    final body = await getJson(_request, '$basePath/mobile-context/');

    if (body is! Map<String, dynamic>) {
      throw const ApiException('Invalid session response.');
    }

    return body;
  }

  Future<bool> isAdmin() async {
    final context = await _getContext();

    return context['is_admin'] == true;
  }

  Future<String> fetchProfileAddress() async {
    final context = await _getContext();

    return (context['address'] as String? ?? '').trim();
  }

  Future<void> createListing(Map<String, String> fields, {XFile? image}) async {
    await _write('POST', '$basePath/listings/', fields: fields, image: image);
  }

  Future<void> updateListing(
    int id,
    Map<String, String> fields, {
    XFile? image,
  }) async {
    await _write(
      'PATCH',
      '$basePath/listings/$id/',
      fields: fields,
      image: image,
    );
  }

  Future<void> deleteListing(int id) async {
    await _write('DELETE', '$basePath/listings/$id/');
  }

  Future<void> createCategory(String name, String description) async {
    await _write(
      'POST',
      '$basePath/categories/',
      fields: {'name': name, 'description': description},
    );
  }

  Future<void> updateCategory(int id, String name, String description) async {
    await _write(
      'PATCH',
      '$basePath/categories/$id/',
      fields: {'name': name, 'description': description},
    );
  }

  Future<void> deleteCategory(int id) async {
    await _write('DELETE', '$basePath/categories/$id/');
  }

  Future<void> _write(
    String method,
    String path, {
    Map<String, String>? fields,
    XFile? image,
  }) async {
    final session = await _getContext();
    final token = session['csrf_token'];

    if (token is! String || token.isEmpty) {
      throw const ApiException('Missing CSRF token. Please sign in again.');
    }

    final headers = Map<String, String>.from(_request.headers);

    headers.removeWhere(
      (key, value) =>
          ['content-type', 'cookie', 'x-csrftoken'].contains(key.toLowerCase()),
    );

    if (!kIsWeb && _request.cookies.isNotEmpty) {
      headers['Cookie'] = _request.cookies.entries
          .map((e) => '${e.key}=${e.value.value}')
          .join('; ');
    }

    headers['X-CSRFToken'] = token;
    headers['Accept'] = 'application/json';

    final client = createClient();

    try {
      final uri = Uri.parse(ApiConfig.url(path));

      final http.BaseRequest request;

      if (image != null) {
        final multipart = http.MultipartRequest(method, uri);

        multipart.fields.addAll(fields ?? {});

        multipart.files.add(
          http.MultipartFile.fromBytes(
            'image',
            await image.readAsBytes(),
            filename: image.name,
          ),
        );

        request = multipart;
      } else {
        final jsonRequest = http.Request(method, uri);

        if (fields != null) {
          headers['Content-Type'] = 'application/json';
          jsonRequest.body = jsonEncode(fields);
        }

        request = jsonRequest;
      }

      request.headers.addAll(headers);

      final streamedResponse = await client
          .send(request)
          .timeout(const Duration(seconds: 30));

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return;
      }

      dynamic body;

      try {
        body = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        body = null;
      }

      throw ApiException(
        body is Map
            ? body.entries.map((e) => '${e.key}: ${e.value}').join('\n')
            : 'Request failed (${response.statusCode}).',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Cannot complete request. Please try again.');
    } finally {
      client.close();
    }
  }

  static List<Map<String, dynamic>> _list(dynamic body) {
    if (body is! List) {
      throw const ApiException('The server sent an unexpected response.');
    }

    return body.cast<Map<String, dynamic>>();
  }
}
