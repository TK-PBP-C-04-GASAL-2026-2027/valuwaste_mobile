import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:http/http.dart' as http;

class AccountForm extends StatefulWidget {
  const AccountForm({
    super.key,
    required this.form,
    required this.onSubmit,
    required this.busy,
  });
  final dom.Element form;
  final bool busy;
  final Future<void> Function(Map<String, String>, List<http.MultipartFile>)
  onSubmit;

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final key = GlobalKey<FormState>();
  final values = <String, String>{};
  final files = <String, XFile>{};

  @override
  void initState() {
    super.initState();
    for (final field in widget.form.querySelectorAll('[name]')) {
      final a = field.attributes;
      final name = a['name']!;
      if (a['type'] == 'checkbox' && !a.containsKey('checked')) continue;
      values[name] = switch (field.localName) {
        'select' =>
          (field.querySelector('option[selected]') ??
                      field.querySelector('option'))
                  ?.attributes['value'] ??
              '',
        'textarea' => field.text,
        _ => a['value'] ?? (a['type'] == 'checkbox' ? 'on' : ''),
      };
    }
    if (values.containsKey('username') && values.containsKey('password')) {
      values['next'] = '/auth/profile/';
    }
  }

  Widget field(dom.Element node) {
    final a = node.attributes;
    final name = a['name']!;
    final label =
        widget.form.querySelector('label[for="${a['id']}"]')?.text.trim() ??
        name;
    switch (a['type']) {
      case 'checkbox':
        return CheckboxListTile(
          title: Text(label),
          value: values.containsKey(name),
          onChanged: (checked) => setState(() {
            if (checked == true) {
              values[name] = a['value'] ?? 'on';
            } else {
              values.remove(name);
            }
          }),
        );
      case 'file':
        return OutlinedButton.icon(
          icon: const Icon(Icons.photo_outlined),
          label: Text(files[name]?.name ?? label),
          onPressed: () async {
            final file = await openFile(
              acceptedTypeGroups: [
                const XTypeGroup(
                  label: 'Profile photo',
                  extensions: ['jpg', 'jpeg', 'png'],
                  mimeTypes: ['image/jpeg', 'image/png'],
                  uniformTypeIdentifiers: ['public.jpeg', 'public.png'],
                ),
              ],
            );
            if (mounted && file != null) setState(() => files[name] = file);
          },
        );
    }
    if (node.localName == 'select') {
      return DropdownButtonFormField<String>(
        decoration: InputDecoration(labelText: label),
        initialValue: values[name],
        items: [
          for (final option in node.querySelectorAll('option'))
            DropdownMenuItem(
              value: option.attributes['value'] ?? option.text,
              child: Text(option.text.trim()),
            ),
        ],
        onChanged: (v) => values[name] = v ?? '',
      );
    }
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      initialValue: values[name],
      obscureText: a['type'] == 'password',
      autocorrect: a['type'] != 'password',
      keyboardType: a['type'] == 'email' ? TextInputType.emailAddress : null,
      maxLines: node.localName == 'textarea' ? 3 : 1,
      onChanged: (v) => values[name] = v,
      validator: (v) => a.containsKey('required') && (v ?? '').trim().isEmpty
          ? 'Enter ${label.toLowerCase()}.'
          : null,
    );
  }

  Future<void> submit() async {
    if (!key.currentState!.validate()) return;
    try {
      final uploads = <http.MultipartFile>[];
      for (final entry in files.entries) {
        uploads.add(
          http.MultipartFile.fromBytes(
            entry.key,
            await entry.value.readAsBytes(),
            filename: entry.value.name,
          ),
        );
      }
      if (mounted) await widget.onSubmit(values, uploads);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read the selected photo.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: key,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final error in widget.form.querySelectorAll(
          '.form-errors,.field-error',
        ))
          Text(
            error.text.trim(),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        for (final node in widget.form.querySelectorAll(
          'input[name],textarea[name],select[name]',
        ))
          if (node.attributes['type'] != 'hidden')
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: field(node),
            ),
        FilledButton(
          onPressed: widget.busy ? null : submit,
          child: Text(
            widget.form.querySelector('button[type=submit]')?.text.trim() ??
                'Save',
          ),
        ),
      ],
    ),
  );
}
