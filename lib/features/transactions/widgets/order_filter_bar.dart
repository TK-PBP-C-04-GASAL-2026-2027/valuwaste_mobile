import 'package:flutter/material.dart';

import '../../../core/widgets/page_header.dart';
import '../data/purchase_order.dart';

class OrderFilterBar extends StatefulWidget {
  const OrderFilterBar({
    super.key,
    required this.status,
    required this.onQueryChanged,
    required this.onStatusChanged,
    required this.onReset,
  });

  final String? status;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String?> onStatusChanged;
  final VoidCallback onReset;

  @override
  State<OrderFilterBar> createState() => _OrderFilterBarState();
}

class _OrderFilterBarState extends State<OrderFilterBar> {
  final TextEditingController _search = TextEditingController();
  int _resetCount = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reset() {
    _search.clear();
    // Supaya dropdown Status kembali ke "All statuses".
    setState(() => _resetCount++);
    widget.onReset();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(
          label: 'Search',
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: widget.onQueryChanged,
            decoration: const InputDecoration(
              hintText: 'Order number or material',
            ),
          ),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Status',
          child: DropdownButtonFormField<String?>(
            key: ValueKey(_resetCount),
            initialValue: widget.status,
            isExpanded: true,
            items: [
              const DropdownMenuItem(value: null, child: Text('All statuses')),
              for (final entry in PurchaseOrder.statusLabels.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: widget.onStatusChanged,
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(onPressed: _reset, child: const Text('Reset')),
        ),
      ],
    );
  }
}
