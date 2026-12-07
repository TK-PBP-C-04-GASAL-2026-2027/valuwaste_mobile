import 'package:flutter/foundation.dart';

import '../data/dashboard_summary.dart';
import '../data/transactions_api.dart';
import 'orders_controller.dart';

class DashboardController extends ChangeNotifier {
  DashboardController(this._api);

  final TransactionsApi _api;

  LoadState _state = LoadState.loading;
  String? _error;
  DashboardSummary? _summary;
  String? _period;
  bool _clearing = false;
  int _loadId = 0;
  bool _disposed = false;

  LoadState get state => _state;
  String? get error => _error;
  DashboardSummary? get summary => _summary;
  bool get clearing => _clearing;

  Future<void> load() async {
    final loadId = ++_loadId;
    // Angka lama tetap tampil selama periode baru dimuat.
    if (_summary == null) {
      _state = LoadState.loading;
      _notify();
    }
    try {
      final summary = await _api.fetchDashboard(period: _period);
      if (loadId != _loadId) return;
      _summary = summary;
      _state = LoadState.ready;
      _error = null;
    } catch (error) {
      if (loadId != _loadId) return;
      _error = errorText(error);
      if (_summary == null) _state = LoadState.failure;
    }
    _notify();
  }

  Future<void> changePeriod(String period) {
    _period = period;
    return load();
  }

  /// Notifikasi langsung hilang, lalu kembali kalau server menolak.
  Future<String?> clearNotifications() async {
    final previous = _summary;
    if (previous == null || previous.notifications.isEmpty || _clearing) {
      return null;
    }
    _summary = previous.withoutNotifications();
    _clearing = true;
    _notify();
    try {
      await _api.clearNotifications();
      return null;
    } catch (error) {
      _summary = previous;
      return errorText(error);
    } finally {
      _clearing = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
