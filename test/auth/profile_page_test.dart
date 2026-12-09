import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';
import 'package:valuwaste_mobile/features/auth/pages/profile_page.dart';

class TestSession extends CookieRequest {
  @override
  Future<void> init() async {}
  @override
  Future<void> persist(String cookies) async {}
}

void main() {
  testWidgets('Django login updates the shared session and logout clears it', (
    tester,
  ) async {
    final session = TestSession();
    DemoAccount? role;
    final server = MockClient((request) async {
      final path = request.url.path;
      if (path == '/auth/api/profile/') {
        expect(request.headers['cookie'], contains('sessionid=sample'));
        return http.Response('{"role_label":"Individual Seller"}', 200);
      }
      if (path == '/auth/profile/' &&
          request.headers['cookie']?.contains('sessionid=sample') == true) {
        return http.Response(
          '<section class="profile-page"><span class="role-badge">Individual Seller</span><form method="post" action="/auth/logout/"><button>Sign out</button></form></section>',
          200,
        );
      }
      if (path == '/auth/api/login/' && request.method == 'POST') {
        expect(request.body, contains('seller-test'));
        expect(request.headers['X-CSRFToken'], 'token');
        expect(request.headers['cookie'], contains('csrftoken=token'));
        return http.Response(
          '{"role":"seller"}',
          200,
          headers: {'set-cookie': 'sessionid=sample; HttpOnly; Path=/'},
        );
      }
      if (path == '/auth/api/logout/') {
        return http.Response(
          '',
          204,
          headers: {'set-cookie': 'sessionid=""; Max-Age=0; Path=/'},
        );
      }
      if (path == '/auth/') return http.Response('<main></main>', 200);
      if (path == '/auth/profile/') {
        return http.Response('', 302, headers: {'location': '/auth/login/'});
      }
      return http.Response(
        '<form class="form-stack"><input type="hidden" name="csrfmiddlewaretoken" value="token"><input name="username"><input name="password" type="password"><button type="submit">Sign in</button></form>',
        200,
        headers: {'set-cookie': 'csrftoken=token; Path=/'},
      );
    });
    await tester.pumpWidget(
      Provider<CookieRequest>.value(
        value: session,
        child: MaterialApp(
          home: ProfilePage(client: server, onSessionChanged: (v) => role = v),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register as seller'));
    await tester.pumpAndSettle();
    expect(find.text('Register as seller'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Register as seller'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'seller-test');
    await tester.enterText(find.byType(TextFormField).last, 'sample password');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(role, DemoAccount.seller);
    expect(session.loggedIn, isTrue);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(session.headers['cookie'], isNot(contains('sessionid')));
    expect(role, isNull);
  });
}
