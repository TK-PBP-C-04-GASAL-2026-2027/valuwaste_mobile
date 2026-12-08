import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../../core/config/api_config.dart';

class AccountPageData {
  AccountPageData(this.uri, this.document, {this.apiRole});
  final String? apiRole;
  final Uri uri;
  final Document document;

  Element? get form => document.querySelector('form.form-stack');
  String get role =>
      apiRole ??
      document
          .querySelector('.profile-page .role-badge')
          ?.text
          .trim()
          .toLowerCase() ??
      '';
}

/// Uses the deployed Django forms and their CSRF tokens. Requests share the
/// session cookie used by the JSON clients in the other mobile modules.
class AccountClient {
  AccountClient(this.session, this.client);
  final CookieRequest session;
  final http.Client client;
  final Uri base = Uri.parse(ApiConfig.baseUrl);

  Uri resolve(String path) {
    final uri = base.resolve(path);
    if (uri.origin != base.origin || !uri.path.startsWith('/auth/')) {
      throw const FormatException('Unexpected account destination.');
    }
    return uri;
  }

  Future<AccountPageData> load(String path) =>
      _send(http.Request('GET', resolve(path)));

  Future<AccountPageData> submit(
    AccountPageData page,
    Element form,
    Map<String, String> fields,
    List<http.MultipartFile> files,
  ) {
    final uri = resolve(
      page.uri.resolve(form.attributes['action'] ?? '').toString(),
    );
    if (uri.path == '/auth/login/' || uri.path == '/auth/logout/') {
      final login = uri.path == '/auth/login/';
      final request = http.Request(
        'POST',
        resolve(login ? '/auth/api/login/' : '/auth/api/logout/'),
      );
      request.headers.addAll({
        'Content-Type': 'application/json',
        'X-CSRFToken': fields['csrfmiddlewaretoken'] ?? '',
        if (!kIsWeb) 'Referer': page.uri.toString(),
      });
      request.body = jsonEncode(
        login
            ? {'username': fields['username'], 'password': fields['password']}
            : <String, String>{},
      );
      return _send(request);
    }
    final request = http.MultipartRequest('POST', uri)
      ..fields.addAll(fields)
      ..files.addAll(files);
    if (!kIsWeb) request.headers['Referer'] = page.uri.toString();
    return _send(request);
  }

  Future<AccountPageData> _send(
    http.BaseRequest request, [
    int hops = 0,
  ]) async {
    await session.init();
    request.followRedirects = kIsWeb;
    request.headers.addAll(session.headers);
    final response = await client
        .send(request)
        .timeout(const Duration(seconds: 20));
    final body = await response.stream
        .bytesToString(utf8)
        .timeout(const Duration(seconds: 20));
    final raw = response.headers['set-cookie'];
    if (raw != null) {
      for (final part in raw.split(RegExp(r',(?=\s*[\w-]+=)'))) {
        final pair = part.split(';').first.trim();
        final i = pair.indexOf('=');
        if (i < 1) continue;
        final name = pair.substring(0, i);
        if (name != 'sessionid' && name != 'csrftoken') continue;
        final value = pair.substring(i + 1);
        if (value.isEmpty ||
            RegExp(r'max-age=0\b', caseSensitive: false).hasMatch(part)) {
          session.cookies.remove(name);
        } else {
          session.cookies[name] = Cookie(name, value, null);
        }
      }
      session.headers['cookie'] = session.cookies.values
          .map((c) => '${c.name}=${c.value}')
          .join('; ');
      session.loggedIn = session.cookies.containsKey('sessionid');
      await session.persist(jsonEncode(session.cookies));
    }
    if (request.url.path == '/auth/api/login/') {
      if (response.statusCode == 400) {
        final error = jsonDecode(body);
        throw FormatException(error['detail'] as String);
      }
      if (response.statusCode == 200) {
        final account = jsonDecode(body);
        if (account is! Map || account['role'] is! String) {
          throw const FormatException('Invalid account response.');
        }
        session.loggedIn = true;
        return load('/auth/profile/');
      }
    }
    if (request.url.path == '/auth/api/logout/' && response.statusCode == 204) {
      session.loggedIn = false;
      return load('/auth/');
    }
    if ([301, 302, 303].contains(response.statusCode)) {
      if (hops >= 5 || response.headers['location'] == null) {
        throw const FormatException('Account redirect failed.');
      }
      final next = request.url.resolve(response.headers['location']!);
      return _send(http.Request('GET', resolve(next.toString())), hops + 1);
    }
    if (response.statusCode != 200) {
      throw FormatException('The server returned HTTP ${response.statusCode}.');
    }
    final doc = html.parse(body);
    final uri = response is http.BaseResponseWithUrl
        ? (response as http.BaseResponseWithUrl).url
        : request.url;
    String? apiRole;
    if (uri.path == '/auth/profile/' &&
        doc.querySelector('.profile-page') != null) {
      final response = await client
          .get(resolve('/auth/api/profile/'), headers: session.headers)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw FormatException(
          'Could not load profile (HTTP ${response.statusCode}).',
        );
      }
      final account = jsonDecode(utf8.decode(response.bodyBytes));
      apiRole = (account['role_label'] as String).toLowerCase();
    }
    final result = AccountPageData(
      resolve(uri.toString()),
      doc,
      apiRole: apiRole,
    );
    if (kIsWeb) {
      if (result.role.isNotEmpty) session.loggedIn = true;
      if (uri.path == '/auth/login/' || uri.path == '/auth/') {
        session.loggedIn = false;
      }
    }
    return result;
  }
}
