/// Tabel riwayat transaksi dari GET report/.
class TransactionReport {
  const TransactionReport({
    required this.title,
    required this.period,
    required this.headers,
    required this.rows,
  });

  factory TransactionReport.fromJson(Map<String, dynamic> json) {
    List<String> texts(dynamic value) =>
        value is List ? value.map((cell) => '$cell').toList() : const [];

    final rows = json['rows'];
    return TransactionReport(
      title: json['title'] as String? ?? '',
      period: json['period'] as String? ?? '',
      headers: texts(json['headers']),
      rows: rows is List ? rows.map(texts).toList() : const [],
    );
  }

  final String title;
  final String period;
  final List<String> headers;
  final List<List<String>> rows;

  /// Isi CSV untuk ditempel ke spreadsheet.
  String toCsv() {
    final lines = [headers, ...rows].map(
      (row) => row.map(_csvCell).join(','),
    );
    return lines.join('\n');
  }

  static String _csvCell(String value) {
    var text = value;
    // Sama seperti exports.safe_cell di web: cegah dibaca sebagai formula.
    if (text.startsWith(RegExp(r'[=+\-@]'))) text = "'$text";
    if (text.contains(RegExp(r'[",\n]'))) {
      text = '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }
}
