import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import 'dashboard_summary.dart';
import 'order_detail.dart';
import 'purchase_order.dart';
import 'ready_bundle.dart';
import 'transaction_report.dart';

/// Error 400 dari server, berisi pesan per field.
class FieldErrorsException extends ApiException {
  FieldErrorsException(this.fieldErrors) : super(_summary(fieldErrors));

  final Map<String, String> fieldErrors;

  static String _summary(Map<String, String> errors) =>
      errors.isEmpty ? 'Please check the form.' : errors.values.first;
}

class TransactionsApi {
  TransactionsApi(this._request, {http.Client? client})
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

  static const String basePath = '/api/v1/transactions';

  /// Daftar pesanan yang boleh dilihat user yang login.
  Future<List<PurchaseOrder>> fetchOrders({
    String query = '',
    String? status,
  }) async {
    final path = _withQuery('$basePath/orders/', query: query, status: status);
    final body = await getJson(_request, path);
    if (body is! List) throw _unexpected;
    return body
        .whereType<Map<String, dynamic>>()
        .map(PurchaseOrder.fromJson)
        .toList();
  }

  /// Detail pesanan beserta langkah pelacakan dan riwayat.
  Future<OrderDetail> fetchDetail(String code) async {
    final body = await getJson(_request, _orderPath(code));
    return _detail(body);
  }

  /// Buyer membatalkan pesanan yang belum dikonfirmasi seller.
  Future<OrderDetail> cancelOrder(String code) async =>
      _detail(await _send('DELETE', _orderPath(code)));

  /// Buyer mengonfirmasi barang sudah diterima.
  Future<OrderDetail> confirmReceipt(String code) async =>
      _detail(await _send('POST', '${_orderPath(code)}receive/'));

  /// Simulasi pembayaran. Tidak ada uang yang dipindahkan.
  Future<OrderDetail> simulatePayment(String code) async =>
      _detail(await _send('POST', '${_orderPath(code)}pay/'));

  /// Seller memajukan bagiannya satu langkah.
  Future<OrderDetail> advanceItem(String code, int itemId) async => _detail(
    await _send('POST', '${_orderPath(code)}items/$itemId/advance/'),
  );

  /// Seller menolak bagiannya yang belum dikonfirmasi.
  Future<OrderDetail> rejectItem(String code, int itemId) async => _detail(
    await _send('POST', '${_orderPath(code)}items/$itemId/reject/'),
  );

  /// Bundle yang siap checkout dan alamat default buyer.
  Future<CheckoutOptions> fetchCheckoutOptions() async {
    final body = await getJson(_request, '$basePath/checkout/bundles/');
    if (body is! Map<String, dynamic>) throw _unexpected;
    return CheckoutOptions.fromJson(body);
  }

  /// Checkout satu bundle menjadi pesanan.
  Future<OrderDetail> checkoutBundle(
    int bundleId, {
    required String deliveryAddress,
    DateTime? requestedDate,
    String notes = '',
  }) async {
    final body = await _send('POST', '$basePath/checkout/bundles/$bundleId/', {
      'delivery_address': deliveryAddress,
      'requested_date': requestedDate == null ? null : dateForApi(requestedDate),
      'notes': notes,
    });
    return _detail(body);
  }

  /// Angka dashboard sesuai role, untuk periode tertentu.
  Future<DashboardSummary> fetchDashboard({String? period}) async {
    var path = '$basePath/dashboard/';
    if (period != null) {
      path += '?${Uri(queryParameters: {'periode': period}).query}';
    }
    final body = await getJson(_request, path);
    if (body is! Map<String, dynamic>) throw _unexpected;
    return DashboardSummary.fromJson(body);
  }

  /// Bersihkan notifikasi dashboard.
  Future<void> clearNotifications() async {
    await _send('DELETE', '$basePath/dashboard/notifications/');
  }

  /// Tabel laporan sesuai filter daftar pesanan.
  Future<TransactionReport> fetchReport({
    String query = '',
    String? status,
  }) async {
    final path = _withQuery('$basePath/report/', query: query, status: status);
    final body = await getJson(_request, path);
    if (body is! Map<String, dynamic>) throw _unexpected;
    return TransactionReport.fromJson(body);
  }

  /// 2026-12-09 -> "2026-12-09".
  static String dateForApi(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String _orderPath(String code) =>
      '$basePath/orders/${Uri.encodeComponent(code)}/';

  static String _withQuery(String path, {String query = '', String? status}) {
    final params = <String, String>{};
    if (query.trim().isNotEmpty) params['q'] = query.trim();
    if (status != null) params['status'] = status;
    if (params.isEmpty) return path;
    return '$path?${Uri(queryParameters: params).query}';
  }

  static const ApiException _unexpected = ApiException(
    'The server sent an unexpected response. Please try again later.',
  );

  /// Kirim POST atau DELETE dengan body JSON.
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
      throw FieldErrorsException(errors);
    }
    throw ApiException('Request failed (${response.statusCode}).');
  }

  static OrderDetail _detail(dynamic body) {
    if (body is! Map<String, dynamic>) throw _unexpected;
    return OrderDetail.fromJson(body);
  }
}
