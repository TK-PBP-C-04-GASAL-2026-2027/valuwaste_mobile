import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:valuwaste_mobile/core/network/api_client.dart';
import 'package:valuwaste_mobile/features/transactions/data/transactions_api.dart';

import 'fixtures.dart';

/// CookieRequest yang sudah login. GET dicatat tanpa ke server.
class _LoggedInRequest extends CookieRequest {
  _LoggedInRequest([this.reply]) {
    headers['cookie'] = 'sessionid=abc';
    headers[mobileClientHeader] = mobileClientValue;
  }

  final dynamic reply;
  String? lastUrl;

  @override
  Future init() async {
    initialized = true;
  }

  @override
  Future<dynamic> get(String url) async {
    lastUrl = url;
    return reply;
  }
}

http.Response _json(Object? body, int status) => http.Response(
  body == null ? '' : jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  test('fetchOrders sends the search and status as query parameters', () async {
    final request = _LoggedInRequest([orderJson()]);
    final api = TransactionsApi(request, client: MockClient((_) async => _json(null, 500)));

    final orders = await api.fetchOrders(query: ' RM-10 ', status: 'PLACED');

    final url = Uri.parse(request.lastUrl!);
    expect(url.path, '/api/v1/transactions/orders/');
    expect(url.queryParameters, {'q': 'RM-10', 'status': 'PLACED'});
    expect(orders.single.code, 'RM-1024');
  });

  test('fetchDashboard sends the period', () async {
    final request = _LoggedInRequest(dashboardJson());
    final api = TransactionsApi(request, client: MockClient((_) async => _json(null, 500)));

    final summary = await api.fetchDashboard(period: 'semua');

    expect(Uri.parse(request.lastUrl!).queryParameters['periode'], 'semua');
    expect(summary.stats, hasLength(3));
  });

  test('cancelOrder sends DELETE with the session cookie and mobile header', () async {
    late http.Request sent;
    final api = TransactionsApi(
      _LoggedInRequest(),
      client: MockClient((request) async {
        sent = request;
        return _json(detailJson(status: 'CANCELLED', canCancel: false), 200);
      }),
    );

    final detail = await api.cancelOrder('RM-1024');

    expect(sent.method, 'DELETE');
    expect(sent.url.path, '/api/v1/transactions/orders/RM-1024/');
    expect(sent.headers['cookie'], 'sessionid=abc');
    expect(sent.headers[mobileClientHeader], mobileClientValue);
    expect(detail.order.status, 'CANCELLED');
  });

  test('advanceItem posts to the item URL', () async {
    late http.Request sent;
    final api = TransactionsApi(
      _LoggedInRequest(),
      client: MockClient((request) async {
        sent = request;
        return _json(detailJson(), 200);
      }),
    );

    await api.advanceItem('RM-1024', 11);

    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/v1/transactions/orders/RM-1024/items/11/advance/');
  });

  test('checkoutBundle sends the delivery data as JSON', () async {
    late http.Request sent;
    final api = TransactionsApi(
      _LoggedInRequest(),
      client: MockClient((request) async {
        sent = request;
        return _json(detailJson(), 201);
      }),
    );

    await api.checkoutBundle(
      5,
      deliveryAddress: 'PT Circular Works',
      requestedDate: DateTime(2026, 12, 9),
    );

    expect(sent.url.path, '/api/v1/transactions/checkout/bundles/5/');
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['delivery_address'], 'PT Circular Works');
    expect(body['requested_date'], '2026-12-09');
    expect(body['notes'], '');
  });

  test('a 400 with field errors becomes FieldErrorsException', () async {
    final api = TransactionsApi(
      _LoggedInRequest(),
      client: MockClient(
        (_) async => _json({
          'delivery_address': ['Enter a delivery address.'],
        }, 400),
      ),
    );

    await expectLater(
      api.checkoutBundle(5, deliveryAddress: ''),
      throwsA(
        isA<FieldErrorsException>().having(
          (e) => e.fieldErrors['delivery_address'],
          'delivery_address',
          'Enter a delivery address.',
        ),
      ),
    );
  });

  test('a DRF detail message becomes ApiException', () async {
    final api = TransactionsApi(
      _LoggedInRequest(),
      client: MockClient(
        (_) async => _json({'detail': 'An order confirmed by a seller cannot be cancelled.'}, 400),
      ),
    );

    await expectLater(
      api.cancelOrder('RM-1024'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'An order confirmed by a seller cannot be cancelled.',
        ),
      ),
    );
  });

  test('clearNotifications accepts an empty 204 response', () async {
    late http.Request sent;
    final api = TransactionsApi(
      _LoggedInRequest(),
      client: MockClient((request) async {
        sent = request;
        return _json(null, 204);
      }),
    );

    await api.clearNotifications();

    expect(sent.method, 'DELETE');
    expect(sent.url.path, '/api/v1/transactions/dashboard/notifications/');
  });

  test('an unexpected GET response becomes ApiException', () async {
    final api = TransactionsApi(
      _LoggedInRequest({'not': 'a list'}),
      client: MockClient((_) async => _json(null, 500)),
    );

    await expectLater(api.fetchOrders(), throwsA(isA<ApiException>()));
  });
}
