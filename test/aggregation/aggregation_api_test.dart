import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:valuwaste_mobile/core/network/api_client.dart';
import 'package:valuwaste_mobile/features/aggregation/data/aggregation_api.dart';
import 'package:valuwaste_mobile/features/aggregation/data/request_detail.dart';

import 'fixtures.dart';

/// CookieRequest yang sudah login.
class _LoggedInRequest extends CookieRequest {
  _LoggedInRequest() {
    headers['cookie'] = 'sessionid=abc';
    headers[mobileClientHeader] = mobileClientValue;
  }

  @override
  Future init() async {
    initialized = true;
  }
}

http.Response _json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  test('createRequest sends JSON with the session cookie and mobile header', () async {
    late http.Request sent;
    final api = AggregationApi(
      _LoggedInRequest(),
      client: MockClient((request) async {
        sent = request;
        return _json(detailJson(), 201);
      }),
    );

    final detail = await api.createRequest(
      title: 'PET for October',
      categoryId: 1,
      targetKg: 100,
      strategy: SupplyStrategy.fewestSellers,
    );

    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/v1/aggregation/requests/');
    expect(sent.headers['cookie'], 'sessionid=abc');
    expect(sent.headers[mobileClientHeader], mobileClientValue);
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['category'], 1);
    expect(body['target_quantity_kg'], '100.00');
    expect(body['max_price_per_kg'], isNull);
    expect(body['strategy'], 'FEWEST_SELLERS');
    expect(detail.bundle!.items, hasLength(2));
  });

  test('updateRequest and removeItem use PATCH and DELETE', () async {
    final sent = <String>[];
    final api = AggregationApi(
      _LoggedInRequest(),
      client: MockClient((request) async {
        sent.add('${request.method} ${request.url.path}');
        return _json(detailJson(), 200);
      }),
    );

    await api.updateRequest(1, title: 'New title', targetKg: 120);
    await api.removeItem(1, 11);
    await api.cancelRequest(1);

    expect(sent, [
      'PATCH /api/v1/aggregation/requests/1/',
      'DELETE /api/v1/aggregation/requests/1/bundle/items/11/',
      'DELETE /api/v1/aggregation/requests/1/',
    ]);
  });

  test('field errors (400) become a ValidationException', () async {
    final api = AggregationApi(
      _LoggedInRequest(),
      client: MockClient(
        (_) async => _json({
          'target_quantity_kg': [
            'Ensure this value is greater than or equal to 0.01.',
          ],
        }, 400),
      ),
    );

    await expectLater(
      api.createRequest(title: '', categoryId: 1, targetKg: 0),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.fieldErrors['target_quantity_kg'],
          'target error',
          startsWith('Ensure this value'),
        ),
      ),
    );
  });

  test('a DRF "detail" message becomes an ApiException', () async {
    final api = AggregationApi(
      _LoggedInRequest(),
      client: MockClient(
        (_) async => _json({
          'detail': 'Authentication credentials were not provided.',
        }, 403),
      ),
    );

    await expectLater(
      api.confirmBundle(1),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Authentication credentials were not provided.',
        ),
      ),
    );
  });
}
