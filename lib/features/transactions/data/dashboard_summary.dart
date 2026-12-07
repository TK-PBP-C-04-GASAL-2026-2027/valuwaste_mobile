import 'purchase_order.dart';

class PeriodOption {
  const PeriodOption({required this.value, required this.label});

  factory PeriodOption.fromJson(Map<String, dynamic> json) => PeriodOption(
    value: json['value'] as String? ?? '',
    label: json['label'] as String? ?? '',
  );

  final String value;
  final String label;
}

class DashboardStat {
  const DashboardStat({
    required this.label,
    required this.value,
    required this.unit,
  });

  factory DashboardStat.fromJson(Map<String, dynamic> json) => DashboardStat(
    label: json['label'] as String? ?? '',
    value: (json['value'] as num?)?.toDouble() ?? 0,
    unit: json['unit'] as String? ?? 'count',
  );

  final String label;
  final double value;

  /// "rp", "kg", atau "count".
  final String unit;

  String get display {
    if (unit == 'rp') return PurchaseOrder.formatRupiah(value);
    if (unit == 'kg') return PurchaseOrder.formatKg(value);
    return value.round().toString();
  }
}

class DashboardNotification {
  const DashboardNotification({
    required this.id,
    required this.orderCode,
    required this.message,
    this.time,
  });

  factory DashboardNotification.fromJson(Map<String, dynamic> json) =>
      DashboardNotification(
        id: json['id'] as int? ?? 0,
        orderCode: json['order'] as String? ?? '',
        message: json['message'] as String? ?? '',
        time: DateTime.tryParse(json['time'] as String? ?? '')?.toLocal(),
      );

  final int id;
  final String orderCode;
  final String message;
  final DateTime? time;
}

/// Isi GET dashboard/. Angka yang dikirim server menyesuaikan role.
class DashboardSummary {
  const DashboardSummary({
    required this.role,
    required this.period,
    required this.periods,
    required this.stats,
    required this.notifications,
    required this.notificationCount,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String key) {
      final value = json[key];
      if (value is! List) return const [];
      return value.whereType<Map<String, dynamic>>().toList();
    }

    return DashboardSummary(
      role: json['role'] as String? ?? '',
      period: json['period'] as String? ?? '',
      periods: list('periods').map(PeriodOption.fromJson).toList(),
      stats: list('stats').map(DashboardStat.fromJson).toList(),
      notifications: list(
        'notifications',
      ).map(DashboardNotification.fromJson).toList(),
      notificationCount: json['notification_count'] as int? ?? 0,
    );
  }

  final String role;
  final String period;
  final List<PeriodOption> periods;
  final List<DashboardStat> stats;
  final List<DashboardNotification> notifications;
  final int notificationCount;

  bool get isBuyer => role == 'BUYER';

  DashboardSummary withoutNotifications() => DashboardSummary(
    role: role,
    period: period,
    periods: periods,
    stats: stats,
    notifications: const [],
    notificationCount: 0,
  );
}
