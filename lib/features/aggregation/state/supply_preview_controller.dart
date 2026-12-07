import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/aggregation_api.dart';
import '../data/request_detail.dart';

enum PreviewStatus { idle, loading, ready, failure }

class SupplyPreviewController extends ChangeNotifier {
  SupplyPreviewController(
    this._api, {
    this.debounce = const Duration(milliseconds: 500),
  });

  final AggregationApi _api;
  final Duration debounce;

  PreviewStatus _status = PreviewStatus.idle;
  SupplyPreview? _preview;
  String? _error;
  Timer? _timer;
  int _requestId = 0;
  bool _disposed = false;

  PreviewStatus get status => _status;
  SupplyPreview? get preview => _preview;
  String? get error => _error;

  void update({
    int? categoryId,
    double? quantityKg,
    double? maxPricePerKg,
    SupplyStrategy strategy = SupplyStrategy.cheapest,
  }) {
    _timer?.cancel();
    if (categoryId == null || quantityKg == null || quantityKg <= 0) {
      _requestId++;
      _status = PreviewStatus.idle;
      _preview = null;
      _notify();
      return;
    }
    _timer = Timer(debounce, () async {
      final id = ++_requestId;
      _status = PreviewStatus.loading;
      _notify();
      try {
        final result = await _api.preview(
          categoryId: categoryId,
          quantityKg: quantityKg,
          maxPricePerKg: maxPricePerKg,
          strategy: strategy,
        );
        if (id != _requestId) return;
        _preview = result;
        _status = PreviewStatus.ready;
      } catch (error) {
        if (id != _requestId) return;
        _error = error is ApiException ? error.message : null;
        _status = PreviewStatus.failure;
      }
      _notify();
    });
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
