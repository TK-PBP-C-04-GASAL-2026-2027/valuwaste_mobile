import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../../core/config/api_config.dart';

class AccountPageData {
  AccountPageData(this.uri, this.document);
  final Uri uri;
  final Document document;

  Element? get form => document.querySelector('form.form-stack');
  String get role =>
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
    final result = AccountPageData(resolve(uri.toString()), doc);
    if (kIsWeb) {
      if (result.role.isNotEmpty) session.loggedIn = true;
      if (uri.path == '/auth/login/' || uri.path == '/auth/') {
        session.loggedIn = false;
      }
    }
    return result;
  }
}
