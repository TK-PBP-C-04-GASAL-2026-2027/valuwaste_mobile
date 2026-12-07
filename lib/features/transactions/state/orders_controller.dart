import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/purchase_order.dart';
import '../data/transactions_api.dart';

enum LoadState { loading, ready, failure }

/// Pesan error yang aman ditampilkan ke pengguna.
String errorText(Object error) => error is ApiException
    ? error.message
    : 'Something went wrong. Please try again.';

class OrdersController extends ChangeNotifier {
  OrdersController(
    this._api, {
    this.debounce = const Duration(milliseconds: 400),
  });

  final TransactionsApi _api;
  final Duration debounce;

  LoadState _state = LoadState.loading;
  String? _error;
  List<PurchaseOrder> _orders = const [];
  String _query = '';
  String? _status;
  Timer? _debounceTimer;
  int _loadId = 0;
  bool _disposed = false;

  LoadState get state => _state;
  String? get error => _error;
  List<PurchaseOrder> get orders => _orders;
  String get query => _query;
  String? get status => _status;

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> load({bool showSpinner = true}) async {
    // Hasil dari pemanggilan lama diabaikan.
    final loadId = ++_loadId;
    if (showSpinner) {
      _state = LoadState.loading;
      _error = null;
      _notify();
    }
    try {
      final orders = await _api.fetchOrders(query: _query, status: _status);
      if (loadId != _loadId) return null;
      _orders = orders;
      _state = LoadState.ready;
      _error = null;
    } catch (error) {
      if (loadId != _loadId) return null;
      _error = errorText(error);
      if (showSpinner || _orders.isEmpty) _state = LoadState.failure;
    }
    _notify();
    return _error;
  }

  Future<String?> refresh() => load(showSpinner: false);

  /// Request baru dikirim 400 ms setelah berhenti mengetik.
  void search(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      _query = query.trim();
      load();
    });
  }

  void setStatus(String? status) {
    if (status == _status) return;
    _status = status;
    load();
  }

  void reset() {
    _debounceTimer?.cancel();
    _query = '';
    _status = null;
    load();
  }

  /// Ganti pesanan di daftar, atau tambahkan di atas kalau belum ada.
  void upsert(PurchaseOrder order) {
    final index = _orders.indexWhere((o) => o.code == order.code);
    if (index == -1) {
      _orders = [order, ..._orders];
    } else {
      _orders = [for (final o in _orders) o.code == order.code ? order : o];
    }
    _state = LoadState.ready;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}
