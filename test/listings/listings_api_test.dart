import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import 'package:valuwaste_mobile/core/network/api_client.dart';
import 'package:valuwaste_mobile/features/listings/data/listings_api.dart';

import 'fixtures.dart';

class FakeCookieRequest extends CookieRequest {
  FakeCookieRequest(this.reply);

  dynamic reply;
  String? lastUrl;

  @override
  Future<dynamic> get(String url) async {
    lastUrl = url;
    return reply;
  }
}

void main() {
  late FakeCookieRequest request;
  late ListingsApi api;

  setUp(() {
    request = FakeCookieRequest([]);
    api = ListingsApi(request);
  });

  group('ListingsApi - read operations', () {
    test('fetches waste listings', () async {
      request.reply = [listingJson()];

      final listings = await api.fetchListings();

      expect(listings, hasLength(1));
      expect(listings.single.title, 'Plastic bottles');

      final url = Uri.parse(request.lastUrl!);

      expect(url.path, '/api/inventory/listings/');
      expect(url.queryParameters, isEmpty);
    });

    test('sends search, category and status filters', () async {
      request.reply = [listingJson()];

      await api.fetchListings(
        search: ' plastic ',
        categoryId: 1,
        status: 'available',
      );

      final url = Uri.parse(request.lastUrl!);

      expect(url.queryParameters, {
        'search': 'plastic',
        'category': '1',
        'status': 'available',
      });
    });

    test('ignores empty search and status filters', () async {
      await api.fetchListings(search: '   ', status: '');

      final url = Uri.parse(request.lastUrl!);

      expect(url.queryParameters, isEmpty);
    });

    test('handles empty listing response', () async {
      expect(await api.fetchListings(), isEmpty);
    });

    test('fetches waste categories', () async {
      request.reply = [categoryJson()];

      final categories = await api.fetchCategories();

      expect(categories, hasLength(1));
      expect(categories.single.name, 'PET Plastic');

      expect(Uri.parse(request.lastUrl!).path, '/api/inventory/categories/');
    });

    test('rejects invalid list response', () async {
      request.reply = {'unexpected': true};

      await expectLater(api.fetchListings(), throwsA(isA<ApiException>()));
    });

    test('handles API permission error', () async {
      request.reply = {'detail': 'Permission denied.'};

      await expectLater(
        api.fetchListings(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Permission denied.',
          ),
        ),
      );
    });

    test('detects admin role', () async {
      request.reply = {'is_admin': true};

      expect(await api.isAdmin(), isTrue);

      expect(
        Uri.parse(request.lastUrl!).path,
        '/api/inventory/mobile-context/',
      );
    });

    test('detects non-admin role', () async {
      request.reply = {'is_admin': false};

      expect(await api.isAdmin(), isFalse);
    });

    test('fetches and trims profile address', () async {
      request.reply = {'address': ' Depok, Jawa Barat '};

      expect(await api.fetchProfileAddress(), 'Depok, Jawa Barat');
    });

    test('handles missing profile address', () async {
      request.reply = <String, dynamic>{};

      expect(await api.fetchProfileAddress(), '');
    });

    test('rejects invalid mobile context response', () async {
      request.reply = [];

      await expectLater(api.isAdmin(), throwsA(isA<ApiException>()));
    });
  });

  group('ListingsApi - write operations', () {
    setUp(() {
      request.reply = {'csrf_token': 'test-csrf-token', 'is_admin': true};
    });

    Future<void> mockWrite(
      Future<void> Function() action,
      Future<http.Response> Function(http.Request) handler,
    ) async {
      await http.runWithClient(action, () => MockClient(handler));
    }

    test('creates listing using POST and JSON', () async {
      final fields = {
        'title': 'Plastic bottles',
        'quantity': '100',
        'price_per_kg': '5000',
        'category': '1',
        'pickup_location': 'Depok',
        'status': 'available',
      };

      await mockWrite(() => api.createListing(fields), (sent) async {
        expect(sent.method, 'POST');
        expect(sent.url.path, '/api/inventory/listings/');
        expect(sent.headers['X-CSRFToken'], 'test-csrf-token');
        expect(jsonDecode(sent.body), fields);

        return http.Response('{}', 201);
      });
    });

    test('updates listing using PATCH', () async {
      await mockWrite(() => api.updateListing(1, {'title': 'Updated'}), (
        sent,
      ) async {
        expect(sent.method, 'PATCH');
        expect(sent.url.path, '/api/inventory/listings/1/');
        expect(jsonDecode(sent.body), {'title': 'Updated'});

        return http.Response('{}', 200);
      });
    });

    test('deletes listing using DELETE', () async {
      await mockWrite(() => api.deleteListing(1), (sent) async {
        expect(sent.method, 'DELETE');
        expect(sent.url.path, '/api/inventory/listings/1/');

        return http.Response('', 204);
      });
    });

    test('creates category', () async {
      await mockWrite(() => api.createCategory('Glass', 'Glass waste'), (
        sent,
      ) async {
        expect(sent.method, 'POST');
        expect(sent.url.path, '/api/inventory/categories/');
        expect(jsonDecode(sent.body), {
          'name': 'Glass',
          'description': 'Glass waste',
        });

        return http.Response('{}', 201);
      });
    });

    test('updates category', () async {
      await mockWrite(() => api.updateCategory(1, 'Paper', 'Paper waste'), (
        sent,
      ) async {
        expect(sent.method, 'PATCH');
        expect(sent.url.path, '/api/inventory/categories/1/');
        expect(jsonDecode(sent.body), {
          'name': 'Paper',
          'description': 'Paper waste',
        });

        return http.Response('{}', 200);
      });
    });

    test('deletes category', () async {
      await mockWrite(() => api.deleteCategory(1), (sent) async {
        expect(sent.method, 'DELETE');
        expect(sent.url.path, '/api/inventory/categories/1/');

        return http.Response('', 204);
      });
    });

    test('uploads image using multipart request', () async {
      final image = XFile.fromData(
        Uint8List.fromList([65, 66, 67]),
        path: 'plastic.jpg',
        name: 'plastic.jpg',
        mimeType: 'image/jpeg',
      );

      await mockWrite(
        () => api.createListing({'title': 'Plastic'}, image: image),
        (sent) async {
          expect(sent.method, 'POST');

          expect(sent.headers['content-type'], contains('multipart/form-data'));

          expect(sent.body, contains('plastic.jpg'));
          expect(sent.body, contains('Plastic'));
          expect(sent.body, contains('name="image"'));

          return http.Response('{}', 201);
        },
      );
    });

    test('rejects missing CSRF token', () async {
      request.reply = <String, dynamic>{};

      await expectLater(
        api.deleteListing(1),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('Missing CSRF token'),
          ),
        ),
      );
    });

    test('rejects empty CSRF token', () async {
      request.reply = {'csrf_token': ''};

      await expectLater(api.deleteListing(1), throwsA(isA<ApiException>()));
    });

    test('handles JSON validation error', () async {
      await expectLater(
        mockWrite(
          () => api.createListing({'title': ''}),
          (_) async =>
              http.Response('{"title":["This field is required."]}', 400),
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('This field is required.'),
          ),
        ),
      );
    });

    test('handles non-JSON server error', () async {
      await expectLater(
        mockWrite(
          () => api.deleteListing(1),
          (_) async => http.Response('<html>Server error</html>', 500),
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Request failed (500).',
          ),
        ),
      );
    });

    test('handles network exception', () async {
      await expectLater(
        mockWrite(() => api.deleteListing(1), (_) async {
          throw http.ClientException('Network error');
        }),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('Cannot complete request'),
          ),
        ),
      );
    });
  });
}
