import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import 'request_detail.dart';
import 'request_filters.dart';
import 'waste_request.dart';

/// Error 400 dari server, berisi pesan per field.
class ValidationException extends ApiException {
  ValidationException(this.fieldErrors) : super(_summary(fieldErrors));

  final Map<String, String> fieldErrors;

  static String _summary(Map<String, String> errors) =>
      errors.isEmpty ? 'Please check the form.' : errors.values.first;
}

class AggregationApi {
  AggregationApi(this._request, {http.Client? client})
    : _client = client ?? _defaultClient();

  final CookieRequest _request;
  final http.Client _client;

  static http.Client _defaultClient() {
    final client = http.Client();
    // Di web, cookie session hanya terkirim kalau withCredentials aktif.
    if (kIsWeb) {
      final dynamic browser = client;
      browser.withCredentials = true;
    }
    return client;
  }

  static const String basePath = '/api/v1/aggregation';

  /// Daftar request milik buyer yang login.
  Future<List<WasteRequest>> fetchRequests({
    RequestFilters filters = const RequestFilters(),
  }) async {
    final params = filters.apiParams;
    final query = params.isEmpty
        ? ''
        : '?${Uri(queryParameters: params).query}';
    final body = await getJson(_request, '$basePath/requests/$query');
    return _list(body).map(WasteRequest.fromJson).toList();
  }

  /// Daftar kategori untuk pilihan Material.
  Future<List<WasteCategory>> fetchCategories() async {
    final body = await getJson(_request, '$basePath/categories/');
    return _list(body).map(WasteCategory.fromJson).toList();
  }

  /// Detail request beserta bundle dan saran seller.
  Future<RequestDetail> fetchDetail(int id) async {
    final body = await getJson(_request, '$basePath/requests/$id/');
    return _detail(body);
  }

  /// Perkiraan pasokan sebelum request disimpan.
  Future<SupplyPreview> preview({
    required int categoryId,
    required double quantityKg,
    double? maxPricePerKg,
    SupplyStrategy strategy = SupplyStrategy.cheapest,
  }) async {
    final query = Uri(
      queryParameters: {
        'category': '$categoryId',
        'quantity': amountForApi(quantityKg),
        if (maxPricePerKg != null) 'max_price': amountForApi(maxPricePerKg),
        'strategy': strategy.apiValue,
      },
    ).query;
    final body = await getJson(_request, '$basePath/preview/?$query');
    if (body is! Map<String, dynamic>) throw _unexpected;
    return SupplyPreview.fromJson(body);
  }

  /// Buat request baru. Server langsung menyusun bundle.
  Future<RequestDetail> createRequest({
    required String title,
    required int categoryId,
    required double targetKg,
    double? maxPricePerKg,
    String notes = '',
    SupplyStrategy strategy = SupplyStrategy.cheapest,
  }) async {
    final body = await _send('POST', '$basePath/requests/', {
      'title': title,
      'category': categoryId,
      'target_quantity_kg': amountForApi(targetKg),
      'max_price_per_kg': maxPricePerKg == null
          ? null
          : amountForApi(maxPricePerKg),
      'notes': notes,
      'strategy': strategy.apiValue,
    });
    return _detail(body);
  }

  /// Ubah request. Kategori tidak bisa diubah.
  Future<RequestDetail> updateRequest(
    int id, {
    required String title,
    required double targetKg,
    double? maxPricePerKg,
    String notes = '',
  }) async {
    final body = await _send('PATCH', '$basePath/requests/$id/', {
      'title': title,
      'target_quantity_kg': amountForApi(targetKg),
      'max_price_per_kg': maxPricePerKg == null
          ? null
          : amountForApi(maxPricePerKg),
      'notes': notes,
    });
    return _detail(body);
  }

  /// Susun ulang bundle dengan strategi lain.
  Future<RequestDetail> rebuildBundle(int id, SupplyStrategy strategy) async {
    final body = await _send('POST', '$basePath/requests/$id/bundle/', {
      'strategy': strategy.apiValue,
    });
    return _detail(body);
  }

  /// Tambah seller ke bundle.
  Future<RequestDetail> addItem(int id, int listingId, double quantityKg) async {
    final body = await _send('POST', '$basePath/requests/$id/bundle/items/', {
      'listing_id': listingId,
      'quantity_kg': amountForApi(quantityKg),
    });
    return _detail(body);
  }

  /// Ubah jumlah kg dari satu seller.
  Future<RequestDetail> updateItemQuantity(
    int id,
    int itemId,
    double quantityKg,
  ) async {
    final body = await _send(
      'PATCH',
      '$basePath/requests/$id/bundle/items/$itemId/',
      {'quantity_kg': amountForApi(quantityKg)},
    );
    return _detail(body);
  }

  /// Tandai bundle siap checkout.
  Future<RequestDetail> confirmBundle(int id) async {
    final body = await _send('POST', '$basePath/requests/$id/bundle/confirm/');
    return _detail(body);
  }

  /// Batalkan request.
  Future<RequestDetail> cancelRequest(int id) async {
    final body = await _send('DELETE', '$basePath/requests/$id/');
    return _detail(body);
  }

  /// Keluarkan satu seller dari bundle.
  Future<RequestDetail> removeItem(int id, int itemId) async {
    final body = await _send(
      'DELETE',
      '$basePath/requests/$id/bundle/items/$itemId/',
    );
    return _detail(body);
  }

  /// Kosongkan bundle.
  Future<RequestDetail> clearBundle(int id) async {
    final body = await _send('DELETE', '$basePath/requests/$id/bundle/items/');
    return _detail(body);
  }

  static const ApiException _unexpected = ApiException(
    'The server sent an unexpected response. Please try again later.',
  );

  /// Kirim POST, PATCH, atau DELETE dengan body JSON.
  Future<dynamic> _send(
    String method,
    String path, [
    Map<String, dynamic>? data,
  ]) async {
    // Muat cookie session yang tersimpan.
    await _request.init();
    final request = http.Request(method, Uri.parse(ApiConfig.url(path)))
      ..headers.addAll(_request.headers)
      ..headers['Content-Type'] = 'application/json; charset=UTF-8';
    if (data != null) request.body = jsonEncode(data);

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _client.send(request));
    } catch (_) {
      throw const ApiException(
        'Cannot reach the server. Check your internet connection.',
      );
    }

    dynamic body;
    try {
      body = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw _unexpected;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return body;
    if (body is Map && body['detail'] is String) {
      throw ApiException(body['detail'] as String);
    }
    // Error per field.
    if (body is Map) {
      final errors = <String, String>{};
      for (final entry in body.entries) {
        final value = entry.value;
        errors['${entry.key}'] = value is List && value.isNotEmpty
            ? '${value.first}'
            : '$value';
      }
      throw ValidationException(errors);
    }
    throw ApiException('Request failed (${response.statusCode}).');
  }

  static RequestDetail _detail(dynamic body) {
    if (body is! Map<String, dynamic>) throw _unexpected;
    return RequestDetail.fromJson(body);
  }

  static List<Map<String, dynamic>> _list(dynamic body) {
    if (body is! List) throw _unexpected;
    return body.whereType<Map<String, dynamic>>().toList();
  }
}
