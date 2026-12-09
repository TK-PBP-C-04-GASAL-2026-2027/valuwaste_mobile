import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../data/account_client.dart';
import '../data/transport_native.dart'
    if (dart.library.js_interop) '../data/transport_web.dart';
import 'account_form.dart';

// The shell uses this enum to filter module navigation.
enum DemoAccount { seller, buyer, admin }

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.onSessionChanged,
    this.client,
    this.active = true,
  });
  final ValueChanged<DemoAccount?>? onSessionChanged;
  final http.Client? client;
  final bool active;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final transport = widget.client ?? accountTransport();
  late final api = AccountClient(context.read<CookieRequest>(), transport);
  AccountPageData? page;
  DemoAccount? role;
  bool busy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) load('/auth/profile/');
    });
  }

  @override
  void dispose() {
    if (widget.client == null) transport.close();
    super.dispose();
  }

  Future<void> run(Future<AccountPageData> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await action();
      if (!mounted) return;
      final nextRole = switch (result.role) {
        'individual seller' => DemoAccount.seller,
        'company buyer' => DemoAccount.buyer,
        'admin' => DemoAccount.admin,
        _ =>
          result.uri.path == '/auth/login/' || result.uri.path == '/auth/'
              ? null
              : role,
      };
      final sessionChanged =
          role != nextRole ||
          (result.role.isNotEmpty && page?.uri.path == '/auth/login/');
      setState(() {
        page = result;
        role = nextRole;
      });
      if (sessionChanged) widget.onSessionChanged?.call(nextRole);
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is FormatException
              ? e.message
              : 'Cannot reach ValuWaste. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> load(String path) => run(() => api.load(path));

  Widget link(String title, String path) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: OutlinedButton(
      onPressed: busy ? null : () => load(path),
      child: Text(title),
    ),
  );

  Widget action(dom.Element form) {
    final title = form.querySelector('button')?.text.trim() ?? 'Save';
    return TextButton(
      onPressed: busy
          ? null
          : () async {
              if (form.attributes.containsKey('onsubmit') ||
                  ['Block', 'Delete'].contains(title)) {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialog) => AlertDialog(
                    title: Text('$title?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialog),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialog, true),
                        child: Text(title),
                      ),
                    ],
                  ),
                );
                if (confirmed != true || !mounted) return;
              }
              await run(
                () => api.submit(page!, form, {
                  for (final input in form.querySelectorAll('input[name]'))
                    input.attributes['name']!: input.attributes['value'] ?? '',
                }, []),
              );
            },
      child: Text(title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = page;
    final doc = current?.document;
    final form = current?.form;
    final profile = doc?.querySelector('.profile-page');
    final photo = profile?.querySelector('.profile-avatar')?.attributes['src'];
    final path = current?.uri.path;
    final nestedForm =
        path != null &&
        !const {'/auth/', '/auth/login/', '/auth/profile/'}.contains(path);
    return PopScope(
      canPop: !widget.active || !nestedForm,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.active && nestedForm && !busy) {
          load(role == null ? '/auth/login/' : '/auth/profile/');
        }
      },
      child: Scaffold(
        appBar: const VwAppBar(),
        body: ListView(
          padding: VwSpacing.page,
          children: [
            const PageHeader(title: 'Profile'),
            const SizedBox(height: VwSpacing.gap),
            if (busy) const Text('Loading account…'),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (profile != null) ...[
              if (photo != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Image.network(
                    current!.uri.resolve(photo).toString(),
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(Icons.person),
                  ),
                ),
              Text(
                profile.querySelector('.account-summary h3')?.text.trim() ?? '',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                [
                  current!.role,
                  profile.querySelector('.status-badge')?.text.trim(),
                ].nonNulls.join(' · '),
              ),
            ] else if (doc != null && form != null)
              Text(
                doc.querySelector('h1')?.text.trim() ??
                    doc.querySelector('title')?.text.split('·').first.trim() ??
                    'Account',
              ),
            if (form != null)
              AccountForm(
                key: ObjectKey(form),
                form: form,
                busy: busy,
                onSubmit: (fields, files) =>
                    run(() => api.submit(current!, form, fields, files)),
              ),
            if (path == '/auth/manage-users/') ...[
              link('Create user', '/auth/manage-users/create/'),
              for (final row in doc!.querySelectorAll('tbody tr'))
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final cell in row.querySelectorAll('td').take(3))
                          Text(cell.text.trim()),
                        if (row.querySelector('a[href]') case final edit?)
                          link('Edit', edit.attributes['href']!),
                        Wrap(
                          children: [
                            for (final f in row.querySelectorAll(
                              'form[method=post]',
                            ))
                              action(f),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 12),
            if (role == null) ...[
              if (path != '/auth/login/') link('Sign in', '/auth/login/'),
              if (path != '/auth/register/seller/')
                link('Register as seller', '/auth/register/seller/'),
              if (path != '/auth/register/buyer/')
                link('Register as company buyer', '/auth/register/buyer/'),
            ] else ...[
              if (profile == null) link('Back to profile', '/auth/profile/'),
              if (role == DemoAccount.admin && path != '/auth/manage-users/')
                link('Manage users', '/auth/manage-users/'),
              if (profile != null) ...[
                link('Change password', '/auth/profile/password/'),
                for (final f in profile.querySelectorAll('form[action]'))
                  action(f),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
