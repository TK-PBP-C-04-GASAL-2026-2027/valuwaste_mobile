import 'package:flutter/material.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vw_app_bar.dart';
import '../data/aggregation_api.dart';
import '../data/request_detail.dart';
import '../data/waste_request.dart';
import '../state/requests_controller.dart';
import '../widgets/request_filter_form.dart';
import '../widgets/request_row.dart';
import 'request_detail_page.dart';
import 'request_form_page.dart';

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key, this.api});

  /// Diisi API palsu saat test.
  final AggregationApi? api;

  @override
  Widget build(BuildContext context) {
    return Provider<AggregationApi>(
      create: (context) => api ?? AggregationApi(context.read<CookieRequest>()),
      child: ChangeNotifierProvider<RequestsController>(
        create: (context) =>
            RequestsController(context.read<AggregationApi>())..start(),
        child: const _RequestsView(),
      ),
    );
  }
}

class _RequestsView extends StatelessWidget {
  const _RequestsView();

  Future<void> _openCreate(BuildContext context) async {
    final controller = context.read<RequestsController>();
    final api = context.read<AggregationApi>();
    final created = await Navigator.of(context).push<RequestDetail>(
      MaterialPageRoute(
        builder: (_) =>
            RequestFormPage(api: api, categories: controller.categories),
      ),
    );
    if (created == null || !context.mounted) return;
    controller.upsert(created.request);
    _openDetail(context, created.request);
  }

  void _openDetail(BuildContext context, WasteRequest request) {
    final controller = context.read<RequestsController>();
    final api = context.read<AggregationApi>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestDetailPage(
          api: api,
          requestId: request.id,
          onChanged: controller.upsert,
        ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<RequestsController>().refresh();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RequestsController>();
    return Scaffold(
      appBar: const VwAppBar(),
      body: RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: VwSpacing.page,
          children: [
            const PageHeader(
              title: 'Waste requests',
              subtitle:
                  'Enter the quantity you need. Supply from multiple '
                  'sellers is combined to meet your target.',
            ),
            const SizedBox(height: VwSpacing.gap),
            FilledButton(
              onPressed: () => _openCreate(context),
              child: const Text('Create request'),
            ),
            const SizedBox(height: 24),
            RequestFilterForm(
              initial: controller.filters,
              categories: controller.categories,
              onApply: controller.applyFilters,
              onQueryChanged: controller.search,
            ),
            const SizedBox(height: 24),
            ..._results(context, controller),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, RequestsController controller) {
    switch (controller.status) {
      case LoadStatus.loading:
        return const [
          Padding(padding: EdgeInsets.only(top: 24), child: LoadingView()),
        ];
      case LoadStatus.failure:
        return [
          MessageView(
            title: "Couldn't load your requests",
            message: controller.error,
            actionLabel: 'Try again',
            onAction: controller.load,
          ),
        ];
      case LoadStatus.ready:
        final requests = controller.visibleRequests;
        final muted = Theme.of(context).colorScheme.onSurfaceVariant;
        return [
          Text(
            requests.length == 1 ? '1 request' : '${requests.length} requests',
            style: TextStyle(fontSize: 13, height: 17 / 13, color: muted),
          ),
          if (requests.isEmpty)
            const MessageView(
              title: 'No matching requests',
              message:
                  'Try different filters, or create a request to find '
                  'matching seller supply.',
            )
          else
            for (final request in requests)
              RequestRow(
                key: ValueKey(request.id),
                request: request,
                onTap: () => _openDetail(context, request),
              ),
        ];
    }
  }
}
