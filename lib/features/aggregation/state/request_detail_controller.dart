import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/aggregation_api.dart';
import '../data/request_detail.dart';
import '../data/waste_request.dart';
import 'requests_controller.dart';

class RequestDetailController extends ChangeNotifier {
  RequestDetailController(this._api, this.requestId, {this.onChanged});

  final AggregationApi _api;
  final int requestId;

  /// Supaya daftar ikut berubah.
  final ValueChanged<WasteRequest>? onChanged;

  LoadStatus _status = LoadStatus.loading;
  String? _error;
  RequestDetail? _detail;
  bool _busy = false;
  bool _disposed = false;

  LoadStatus get status => _status;
  String? get error => _error;
  RequestDetail? get detail => _detail;

  bool get busy => _busy;

  Future<void> load() async {
    _status = LoadStatus.loading;
    _error = null;
    _notify();
    try {
      _setDetail(await _api.fetchDetail(requestId));
      _status = LoadStatus.ready;
    } catch (error) {
      _error = error is ApiException
          ? error.message
          : 'Something went wrong. Please try again.';
      _status = LoadStatus.failure;
    }
    _notify();
  }

  void replace(RequestDetail detail) {
    _setDetail(detail);
    _notify();
  }

  Future<String?> cancelRequest() => _run(
    () => _api.cancelRequest(requestId),
    optimistic: _detail?.asCancelled(),
  );

  Future<String?> removeItem(BundleItem item) => _run(
    () => _api.removeItem(requestId, item.id),
    optimistic: _detail?.withoutItem(item.id),
  );

  Future<String?> changeQuantity(BundleItem item, double kg) => _run(
    () => _api.updateItemQuantity(requestId, item.id, kg),
    optimistic: _detail?.withItemQuantity(item.id, kg),
  );

  Future<String?> addRecommendation(Recommendation recommendation) => _run(
    () => _api.addItem(
      requestId,
      recommendation.listingId,
      recommendation.suggestedKg,
    ),
  );

  Future<String?> rebuild(SupplyStrategy strategy) =>
      _run(() => _api.rebuildBundle(requestId, strategy));

  Future<String?> clearBundle() => _run(() => _api.clearBundle(requestId));

  Future<String?> confirm() => _run(() => _api.confirmBundle(requestId));

  Future<String?> _run(
    Future<RequestDetail> Function() action, {
    RequestDetail? optimistic,
  }) async {
    // Cegah klik ganda.
    if (_busy) return null;
    final previous = _detail;
    if (optimistic != null) _setDetail(optimistic);
    _busy = true;
    _notify();
    try {
      _setDetail(await action());
      return null;
    } catch (error) {
      // Kembalikan tampilan kalau server menolak.
      if (optimistic != null && previous != null) _setDetail(previous);
      return error is ApiException
          ? error.message
          : 'Something went wrong. Please try again.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  void _setDetail(RequestDetail detail) {
    _detail = detail;
    onChanged?.call(detail.request);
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
