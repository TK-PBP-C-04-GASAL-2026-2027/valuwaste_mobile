import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/market_item.dart';
import '../models/saved_store.dart';

class DiscoveryApi {
  DiscoveryApi(this._request, {http.Client? client})
    : _client = client ?? _defaultClient();

  final CookieRequest _request;
  final http.Client _client;

  static http.Client _defaultClient() {
    final client = http.Client();
    if (kIsWeb) {
      final dynamic browser = client;
      browser.withCredentials = true;
    }
    return client;
  }

  static const String basePath = '/api/v1/market';

  static const ApiException _unexpected = ApiException(
    'The server sent an unexpected response. Please try again later.',
  );

  Future<DiscoverySessionInfo> fetchSession() async {
    final body = await _send('GET', '$basePath/session/');
    if (body is! Map<String, dynamic>) throw _unexpected;
    return DiscoverySessionInfo.fromJson(body);
  }

  Future<List<MarketItem>> fetchMarkets({
    String query = '',
    String province = 'All Provinces',
    String sortPrice = 'Default',
    String sortStock = 'Default',
  }) async {
    final params = <String, String>{};
    if (query.trim().isNotEmpty) params['q'] = query.trim();
    if (province != 'All Provinces' && province.isNotEmpty) {
      params['location'] = province;
    }
    final apiSortPrice = _mapSortPrice(sortPrice);
    if (apiSortPrice != null) params['sort_price'] = apiSortPrice;
    final apiSortStock = _mapSortStock(sortStock);
    if (apiSortStock != null) params['sort_stock'] = apiSortStock;

    final qs = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';
    final body = await _send('GET', '$basePath/markets/$qs');
    if (body is! Map<String, dynamic> || body['results'] is! List) {
      throw _unexpected;
    }
    return (body['results'] as List)
        .whereType<Map<String, dynamic>>()
        .map(MarketItem.fromSummaryJson)
        .toList();
  }

  Future<MarketDetailData> fetchMarketDetail(
    int categoryId, {
    String province = 'All Provinces',
    int? qty,
  }) async {
    final params = <String, String>{};
    if (province != 'All Provinces' && province.isNotEmpty) {
      params['location'] = province;
    }
    if (qty != null && qty > 0) params['qty'] = '$qty';
    final qs = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';
    final body = await _send('GET', '$basePath/markets/$categoryId/$qs');
    if (body is! Map<String, dynamic>) throw _unexpected;
    return MarketDetailData.fromJson(body);
  }

  Future<({int count, List<MarketSupplierListing> results})> searchListings({
    String query = '',
    int? categoryId,
    String province = 'All Provinces',
    int? minPrice,
    int? maxPrice,
    int? minStock,
    int? maxStock,
    String sortPrice = 'Default',
    String sortStock = 'Default',
  }) async {
    final params = <String, String>{};
    if (query.trim().isNotEmpty) params['q'] = query.trim();
    if (categoryId != null) params['category'] = '$categoryId';
    if (province != 'All Provinces' && province.isNotEmpty) {
      params['location'] = province;
    }
    if (minPrice != null) params['min_price'] = '$minPrice';
    if (maxPrice != null) params['max_price'] = '$maxPrice';
    if (minStock != null) params['min_stock'] = '$minStock';
    if (maxStock != null) params['max_stock'] = '$maxStock';
    final apiSortPrice = _mapSortPrice(sortPrice);
    if (apiSortPrice != null) params['sort_price'] = apiSortPrice;
    final apiSortStock = _mapSortStock(sortStock);
    if (apiSortStock != null) params['sort_stock'] = apiSortStock;

    final qs = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';
    final body = await _send('GET', '$basePath/listings/$qs');
    if (body is! Map<String, dynamic> || body['results'] is! List) {
      throw _unexpected;
    }
    final list = (body['results'] as List)
        .whereType<Map<String, dynamic>>()
        .map(MarketSupplierListing.fromJson)
        .toList();
    final count = body['count'] is num
        ? (body['count'] as num).toInt()
        : list.length;
    return (count: count, results: list);
  }

  Future<ListingDetailData> fetchListingDetail(int listingId) async {
    final body = await _send('GET', '$basePath/listings/$listingId/');
    if (body is! Map<String, dynamic>) throw _unexpected;
    return ListingDetailData.fromJson(body);
  }

  Future<SellerProfileData> fetchSellerProfile(int sellerId) async {
    final body = await _send('GET', '$basePath/sellers/$sellerId/');
    if (body is! Map<String, dynamic>) throw _unexpected;
    return SellerProfileData.fromJson(body);
  }

  Future<List<BookmarkedListing>> fetchBookmarks() async {
    final body = await _send('GET', '$basePath/bookmarks/');
    if (body is! List) throw _unexpected;
    return body
        .whereType<Map<String, dynamic>>()
        .map(BookmarkedListing.fromJson)
        .toList();
  }

  Future<({bool saved, BookmarkedListing? bookmark})> toggleBookmark(
    int listingId,
  ) async {
    final body = await _send('POST', '$basePath/bookmarks/toggle/', {
      'listing_id': listingId,
    });
    if (body is! Map<String, dynamic>) throw _unexpected;
    final saved = body['saved'] == true;
    final rawBm = body['bookmark'] is Map<String, dynamic>
        ? BookmarkedListing.fromJson(body['bookmark'] as Map<String, dynamic>)
        : null;
    return (saved: saved, bookmark: rawBm);
  }

  Future<BookmarkedListing> updateBookmarkNote(
    int bookmarkId,
    String note,
  ) async {
    final body = await _send('PATCH', '$basePath/bookmarks/$bookmarkId/', {
      'note': note,
    });
    if (body is! Map<String, dynamic>) throw _unexpected;
    return BookmarkedListing.fromJson(body);
  }

  Future<void> deleteBookmark(int bookmarkId) async {
    await _send('DELETE', '$basePath/bookmarks/$bookmarkId/');
  }

  Future<List<SavedSearchAlert>> fetchSavedSearches() async {
    final body = await _send('GET', '$basePath/saved-searches/');
    if (body is! List) throw _unexpected;
    return body
        .whereType<Map<String, dynamic>>()
        .map(SavedSearchAlert.fromJson)
        .toList();
  }

  Future<SavedSearchAlert> createSavedSearch({
    required String name,
    String keyword = '',
    int? categoryId,
    String province = 'All Provinces',
    int? maxPrice,
    int? minStock,
    String sortPrice = 'Default',
    String sortStock = 'Default',
  }) async {
    final sort = _mapSavedSearchSort(sortPrice, sortStock);
    final body = await _send('POST', '$basePath/saved-searches/', {
      'name': name,
      'keyword': keyword,
      'category': categoryId,
      'location': province == 'All Provinces' ? '' : province,
      'max_price': maxPrice,
      'min_quantity': minStock,
      'sort': sort,
    });
    if (body is! Map<String, dynamic>) throw _unexpected;
    return SavedSearchAlert.fromJson(body);
  }

  Future<SavedSearchAlert> renameSavedSearch(
    int searchId,
    String newName,
  ) async {
    final body = await _send('PATCH', '$basePath/saved-searches/$searchId/', {
      'name': newName,
    });
    if (body is! Map<String, dynamic>) throw _unexpected;
    return SavedSearchAlert.fromJson(body);
  }

  Future<void> deleteSavedSearch(int searchId) async {
    await _send('DELETE', '$basePath/saved-searches/$searchId/');
  }

  static String? _mapSortPrice(String label) => switch (label) {
    'Lowest Price' => 'price_asc',
    'Highest Price' => 'price_desc',
    _ => null,
  };

  static String? _mapSortStock(String label) => switch (label) {
    'Highest Stock' => 'stock_desc',
    'Lowest Stock' => 'stock_asc',
    _ => null,
  };

  static String _mapSavedSearchSort(String sortPrice, String sortStock) {
    if (sortPrice == 'Lowest Price') return 'price';
    if (sortStock == 'Highest Stock') return 'stock';
    return 'fair';
  }

  Future<dynamic> _send(
    String method,
    String path, [
    Map<String, dynamic>? data,
  ]) async {
    await _request.init();
    final request = http.Request(method, Uri.parse(ApiConfig.url(path)))
      ..headers.addAll(_request.headers)
      ..headers[mobileClientHeader] = mobileClientValue;
    if (data != null) {
      request.headers['Content-Type'] = 'application/json; charset=UTF-8';
      request.body = jsonEncode(data);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request),
      ).timeout(const Duration(seconds: 20));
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
    if (body is Map) {
      for (final value in body.values) {
        if (value is List && value.isNotEmpty) {
          throw ApiException('${value.first}');
        }
        if (value is String && value.isNotEmpty) {
          throw ApiException(value);
        }
      }
    }
    throw ApiException('Request failed (${response.statusCode}).');
  }
}
