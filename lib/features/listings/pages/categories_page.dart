import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';

import '../data/listings_api.dart';
import '../data/waste_category.dart';
import '../../../core/widgets/vw_app_bar.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, required this.api, this.showMenu = false});

  final ListingsApi api;
  final bool showMenu;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  late Future<List<WasteCategory>> _future;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _future = widget.api.fetchCategories();
  }

  Future<void> _reload() async {
    final future = widget.api.fetchCategories();

    setState(() {
      _future = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _runMutation(
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      await action();

      if (!mounted) return;

      _showMessage(successMessage);

      await _reload();
    } catch (e) {
      if (!mounted) return;

      _showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _openEditor({WasteCategory? category}) async {
    if (_isBusy) return;

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        return _CategoryDialog(category: category);
      },
    );

    if (!mounted || result == null) return;

    final name = result['name']!;
    final description = result['description']!;

    if (category == null) {
      await _runMutation(
        () => widget.api.createCategory(name, description),
        'Category created successfully.',
      );
    } else {
      await _runMutation(
        () => widget.api.updateCategory(category.id, name, description),
        'Category updated successfully.',
      );
    }
  }

  Future<void> _deleteCategory(WasteCategory category) async {
    if (_isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete category?'),
          content: Text(
            'Are you sure you want to delete '
            '"${category.name}"?\n\n'
            'Categories used by existing listings '
            'cannot be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    await _runMutation(
      () => widget.api.deleteCategory(category.id),
      'Category deleted successfully.',
    );
  }

  Widget _buildCategory(WasteCategory category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 6),

              Text(
                category.description.isEmpty
                    ? 'No description available'
                    : category.description,
                style: const TextStyle(color: AppColors.muted),
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _isBusy
                        ? null
                        : () => _openEditor(category: category),
                    child: const Text('Edit'),
                  ),

                  const SizedBox(width: 8),

                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.dangerTint,
                      foregroundColor: AppColors.danger,
                    ),
                    onPressed: _isBusy ? null : () => _deleteCategory(category),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),

        const Divider(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showMenu
          ? const VwAppBar()
          : AppBar(title: const Text('ValuWaste')),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<WasteCategory>>(
          future: _future,
          builder: (context, snapshot) {
            final categories = snapshot.data ?? <WasteCategory>[];

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: VwSpacing.page,
              children: [
                const PageHeader(
                  title: 'Waste Category Management',
                  subtitle:
                      'Manage the material categories available on ValuWaste.',
                ),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: _isBusy ? null : () => _openEditor(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add category'),
                ),

                if (_isBusy) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],

                const SizedBox(height: 24),

                if (snapshot.connectionState != ConnectionState.done)
                  const LoadingView()
                else if (snapshot.hasError)
                  MessageView(
                    title: "Couldn't load categories",
                    message: snapshot.error.toString(),
                    actionLabel: 'Try again',
                    onAction: _reload,
                  )
                else if (categories.isEmpty)
                  const MessageView(
                    title: 'No categories yet',
                    message: 'Create a category to get started.',
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Category List',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            Text(
                              '${categories.length} '
                              '${categories.length == 1 ? 'category' : 'categories'}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        const Divider(),

                        for (final category in categories)
                          _buildCategory(category),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.category});

  final WasteCategory? category;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  late final TextEditingController _descriptionController;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.category?.name ?? '');

    _descriptionController = TextEditingController(
      text: widget.category?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(context, <String, String>{
      'name': _nameController.text.trim(),
      'description': _descriptionController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit category' : 'New category'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabeledField(
                label: 'Category name',
                child: TextFormField(
                  controller: _nameController,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    hintText: 'e.g. PET Plastic',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Category name is required.';
                    }

                    return null;
                  },
                ),
              ),

              const SizedBox(height: 16),

              LabeledField(
                label: 'Description (optional)',
                child: TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Describe this material category',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save changes' : 'Create category'),
        ),
      ],
    );
  }
}
