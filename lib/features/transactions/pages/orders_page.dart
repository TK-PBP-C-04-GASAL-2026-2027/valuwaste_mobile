import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../data/order_detail.dart';
import '../data/transactions_api.dart';
import '../state/dashboard_controller.dart';
import '../state/orders_controller.dart';
import '../widgets/dashboard_panel.dart';
import '../widgets/order_filter_bar.dart';
import '../widgets/order_row.dart';
import 'checkout_page.dart';
import 'order_detail_page.dart';
import 'report_page.dart';

/// Halaman menu Transactions. Nama class dipakai app_shell.dart.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key, this.api});

  /// Diisi API palsu saat test.
  final TransactionsApi? api;

  @override
  Widget build(BuildContext context) {
    return Provider<TransactionsApi>(
      create: (context) =>
          api ?? TransactionsApi(context.read<CookieRequest>()),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<OrdersController>(
            create: (context) =>
                OrdersController(context.read<TransactionsApi>())..load(),
          ),
          ChangeNotifierProvider<DashboardController>(
            create: (context) =>
                DashboardController(context.read<TransactionsApi>())..load(),
          ),
        ],
        child: const _OrdersView(),
      ),
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  Future<void> _openDetail(BuildContext context, String code) async {
    final orders = context.read<OrdersController>();
    final dashboard = context.read<DashboardController>();
    final api = context.read<TransactionsApi>();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            OrderDetailPage(api: api, code: code, onChanged: orders.upsert),
      ),
    );
    // Angka dashboard ikut berubah setelah ada aksi di detail.
    dashboard.load();
  }

  Future<void> _openCheckout(BuildContext context) async {
    final orders = context.read<OrdersController>();
    final api = context.read<TransactionsApi>();
    final created = await Navigator.of(context).push<OrderDetail>(
      MaterialPageRoute(builder: (_) => CheckoutPage(api: api)),
    );
    if (created == null || !context.mounted) return;
    orders.upsert(created.order);
    await _openDetail(context, created.order.code);
  }

  void _openReport(BuildContext context) {
    final orders = context.read<OrdersController>();
    final api = context.read<TransactionsApi>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ReportPage(api: api, query: orders.query, status: orders.status),
      ),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final dashboard = context.read<DashboardController>();
    final error = await context.read<OrdersController>().refresh();
    await dashboard.load();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersController>();
    final summary = context.watch<DashboardController>().summary;
    return Scaffold(
      appBar: const VwAppBar(),
      body: RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: VwSpacing.page,
          children: [
            const PageHeader(
              title: 'Transactions',
              subtitle: 'Track every order from checkout to payment.',
            ),
            const SizedBox(height: VwSpacing.gap),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (summary != null && summary.isBuyer)
                  FilledButton(
                    onPressed: () => _openCheckout(context),
                    child: const Text('Check out a bundle'),
                  ),
                OutlinedButton(
                  onPressed: () => _openReport(context),
                  child: const Text('Generate report'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const DashboardPanel(),
            const SizedBox(height: 24),
            Text('Orders', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            OrderFilterBar(
              status: orders.status,
              onQueryChanged: orders.search,
              onStatusChanged: orders.setStatus,
              onReset: orders.reset,
            ),
            const SizedBox(height: 24),
            ..._results(context, orders),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, OrdersController controller) {
    if (controller.state == LoadState.loading) {
      return const [
        Padding(padding: EdgeInsets.only(top: 24), child: LoadingView()),
      ];
    }
    if (controller.state == LoadState.failure) {
      return [
        MessageView(
          title: "Couldn't load your orders",
          message: controller.error,
          actionLabel: 'Try again',
          onAction: controller.load,
        ),
      ];
    }
    final orders = controller.orders;
    if (orders.isEmpty) {
      return const [
        MessageView(
          title: 'No orders yet',
          message: 'Orders placed through the marketplace appear here.',
        ),
      ];
    }
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return [
      Text(
        orders.length == 1 ? '1 order' : '${orders.length} orders',
        style: TextStyle(fontSize: 13, height: 17 / 13, color: muted),
      ),
      for (var i = 0; i < orders.length; i++)
        OrderRow(
          order: orders[i],
          showDivider: i < orders.length - 1,
          onTap: () => _openDetail(context, orders[i].code),
        ),
    ];
  }
}

