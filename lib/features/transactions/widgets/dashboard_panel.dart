import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/vw_colors.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../data/dashboard_summary.dart';
import '../data/purchase_order.dart';
import '../state/dashboard_controller.dart';
import '../state/orders_controller.dart';
import 'detail_parts.dart';

/// Ringkasan dashboard sesuai role, filter periode, dan notifikasi.
class DashboardPanel extends StatelessWidget {
  const DashboardPanel({super.key});

  Future<void> _clear(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<DashboardController>().clearNotifications();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(error ?? 'Notifications cleared.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final summary = controller.summary;
    if (controller.state == LoadState.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: LoadingView(),
      );
    }
    if (controller.state == LoadState.failure || summary == null) {
      return MessageView(
        title: "Couldn't load the dashboard",
        message: controller.error,
        actionLabel: 'Try again',
        onAction: controller.load,
      );
    }
    return PaperBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Dashboard', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          LabeledField(
            label: 'Period',
            child: DropdownButtonFormField<String>(
              key: ValueKey('period-${summary.period}'),
              initialValue: summary.period,
              isExpanded: true,
              items: [
                for (final option in summary.periods)
                  DropdownMenuItem(
                    value: option.value,
                    child: Text(option.label),
                  ),
              ],
              onChanged: (value) {
                if (value != null) controller.changePeriod(value);
              },
            ),
          ),
          const SizedBox(height: 16),
          _StatGrid(stats: summary.stats),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Notifications (${summary.notificationCount})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              TextButton(
                onPressed: summary.notifications.isEmpty || controller.clearing
                    ? null
                    : () => _clear(context),
                child: const Text('Clear'),
              ),
            ],
          ),
          if (summary.notifications.isEmpty)
            const Text('No new notifications.')
          else
            for (final note in summary.notifications) _NoteRow(note: note),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});

  final List<DashboardStat> stats;

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final stat in stats)
              Container(
                width: width,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: vw.head,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stat.label,
                      style: TextStyle(fontSize: 13, color: vw.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stat.display,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.note});

  final DashboardNotification note;

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('#${note.orderCode} · ${note.message}'),
          Text(
            PurchaseOrder.formatDate(note.time),
            style: TextStyle(fontSize: 12, color: vw.muted),
          ),
        ],
      ),
    );
  }
}
