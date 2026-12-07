import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../data/transaction_report.dart';
import '../data/transactions_api.dart';
import '../state/orders_controller.dart';

/// Laporan riwayat transaksi sesuai filter di halaman Transactions.
class ReportPage extends StatefulWidget {
  const ReportPage({
    super.key,
    required this.api,
    this.query = '',
    this.status,
  });

  final TransactionsApi api;
  final String query;
  final String? status;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  late Future<TransactionReport> _future = _load();

  Future<TransactionReport> _load() =>
      widget.api.fetchReport(query: widget.query, status: widget.status);

  void _retry() => setState(() => _future = _load());

  Future<void> _copy(TransactionReport report) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: report.toCsv()));
    messenger.showSnackBar(
      const SnackBar(content: Text('CSV copied. Paste it into a spreadsheet.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ValuWaste')),
      body: FutureBuilder<TransactionReport>(
        future: _future,
        builder: (context, snapshot) {
          return ListView(
            padding: VwSpacing.page,
            children: [
              const PageHeader(
                title: 'Transaction report',
                subtitle: 'Uses the search and status filters from '
                    'Transactions.',
              ),
              const SizedBox(height: 24),
              ..._content(snapshot),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _content(AsyncSnapshot<TransactionReport> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const [LoadingView()];
    }
    final report = snapshot.data;
    if (snapshot.hasError || report == null) {
      return [
        MessageView(
          title: "Couldn't generate the report",
          message: errorText(snapshot.error ?? 'unknown'),
          actionLabel: 'Try again',
          onAction: _retry,
        ),
      ];
    }
    final count = report.rows.length;
    return [
      Text(report.title, style: Theme.of(context).textTheme.titleMedium),
      Text('${report.period} · ${count == 1 ? '1 row' : '$count rows'}'),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: count == 0 ? null : () => _copy(report),
        child: const Text('Copy CSV'),
      ),
      const SizedBox(height: 16),
      if (count == 0)
        const MessageView(
          title: 'Nothing to report',
          message: 'No transaction matches the current filters.',
        )
      else
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              for (final header in report.headers)
                DataColumn(label: Text(header)),
            ],
            rows: [
              for (final row in report.rows)
                DataRow(cells: [for (final cell in row) DataCell(Text(cell))]),
            ],
          ),
        ),
    ];
  }
}
