import 'package:flutter/foundation.dart';

import '../data/order_detail.dart';
import '../data/purchase_order.dart';
import '../data/transactions_api.dart';
import 'orders_controller.dart';

class OrderDetailController extends ChangeNotifier {
  OrderDetailController(this._api, this.code, {this.onChanged});

  final TransactionsApi _api;
  final String code;

  /// Supaya daftar pesanan ikut berubah.
  final ValueChanged<PurchaseOrder>? onChanged;

  LoadState _state = LoadState.loading;
  String? _error;
  OrderDetail? _detail;
  bool _busy = false;
  bool _disposed = false;

  LoadState get state => _state;
  String? get error => _error;
  OrderDetail? get detail => _detail;
  bool get busy => _busy;

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> load({bool showSpinner = true}) async {
    if (showSpinner) {
      _state = LoadState.loading;
      _error = null;
      _notify();
    }
    try {
      _setDetail(await _api.fetchDetail(code));
      _state = LoadState.ready;
      _error = null;
    } catch (error) {
      _error = errorText(error);
      // Saat tarik-untuk-memuat-ulang, detail lama tetap tampil.
      if (showSpinner || _detail == null) _state = LoadState.failure;
    }
    _notify();
    return _error;
  }

  Future<String?> cancel() => _run(
    () => _api.cancelOrder(code),
    optimistic: _detail?.asCancelled(),
  );

  Future<String?> confirmReceipt() => _run(() => _api.confirmReceipt(code));

  Future<String?> pay() => _run(() => _api.simulatePayment(code));

  Future<String?> advance(OrderItem item) => _run(
    () => _api.advanceItem(code, item.id),
    optimistic: _detail?.withItem(item.advanced()),
  );

  Future<String?> reject(OrderItem item) => _run(
    () => _api.rejectItem(code, item.id),
    optimistic: _detail?.withItem(item.rejected()),
  );

  Future<String?> _run(
    Future<OrderDetail> Function() action, {
    OrderDetail? optimistic,
  }) async {
    // Cegah klik ganda.
    if (_busy) return null;
    final previous = _detail;
    if (optimistic != null) _detail = optimistic;
    _busy = true;
    _notify();
    try {
      _setDetail(await action());
      return null;
    } catch (error) {
      // Kembalikan tampilan kalau server menolak.
      _detail = previous;
      return errorText(error);
    } finally {
      _busy = false;
      _notify();
    }
  }

  void _setDetail(OrderDetail detail) {
    _detail = detail;
    onChanged?.call(detail.order);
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
