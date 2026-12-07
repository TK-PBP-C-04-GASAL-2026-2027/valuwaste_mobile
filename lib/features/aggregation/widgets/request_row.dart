import 'package:flutter/material.dart';

import '../data/waste_request.dart';
import 'fulfilment_bar.dart';

const Color _rowLine = Color(0xFFD6DBC4);
const Color _lime = Color(0xFFB9ED83);
const Color _head = Color(0xFFE1EBCB);
const Color _text = Color(0xFF132B20);
const Color _muted = Color(0xFF66745E);

class RequestRow extends StatelessWidget {
  const RequestRow({super.key, required this.request, this.onTap});

  final WasteRequest request;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const mutedSmall = TextStyle(
      fontSize: 13,
      height: 17 / 13,
      color: _muted,
    );
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: _rowLine)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.displayTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                height: 20 / 15,
                fontWeight: FontWeight.w600,
                color: _text,
              ),
            ),
            const SizedBox(height: 4),
            Text(request.categoryName, style: mutedSmall),
            const SizedBox(height: 12),
            FulfilmentBar(
              fulfilledKg: request.fulfilledKg,
              targetKg: request.targetKg,
              percent: request.fulfillmentPercent,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                StatusPill(request: request),
                const Spacer(),
                Text(formatDate(request.createdAt), style: mutedSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.request});

  final WasteRequest request;

  @override
  Widget build(BuildContext context) {
    Color background = _head;
    Color foreground = _text;
    if (request.status == WasteRequest.statusBundled) {
      background = _lime;
    } else if (request.status == WasteRequest.statusCheckedOut) {
      background = const Color(0xFFE4E2CF);
      foreground = _muted;
    } else if (request.status == WasteRequest.statusCancelled) {
      background = const Color(0xFFF3D9CF);
      foreground = const Color(0xFF7D2A13);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        request.statusLabel,
        style: TextStyle(
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
