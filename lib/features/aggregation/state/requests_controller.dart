import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/aggregation_api.dart';
import '../data/request_filters.dart';
import '../data/waste_request.dart';

enum LoadStatus { loading, ready, failure }

class RequestsController extends ChangeNotifier {
  RequestsController(
    this._api, {
    this.debounce = const Duration(milliseconds: 400),
  });

  final AggregationApi _api;
  final Duration debounce;

  LoadStatus _status = LoadStatus.loading;
  String? _error;
  List<WasteRequest> _requests = const [];
  List<WasteCategory> _categories = const [];
  RequestFilters _filters = const RequestFilters();
  Timer? _debounceTimer;
  int _loadId = 0;
  bool _disposed = false;

  LoadStatus get status => _status;
  String? get error => _error;
  RequestFilters get filters => _filters;
  List<WasteCategory> get categories => _categories;

  /// Filter Material dan Supply dijalankan di HP.
  List<WasteRequest> get visibleRequests => _filters.applyLocal(_requests);

  Future<void> start() async {
    await Future.wait([load(), loadCategories()]);
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> load({bool showSpinner = true}) async {
    // Hasil dari pemanggilan lama diabaikan.
    final loadId = ++_loadId;
    if (showSpinner) {
      _status = LoadStatus.loading;
      _error = null;
      _notify();
    }
    try {
      final requests = await _api.fetchRequests(filters: _filters);
      if (loadId != _loadId) return null;
      _requests = requests;
      _status = LoadStatus.ready;
      _error = null;
    } catch (error) {
      if (loadId != _loadId) return null;
      _error = error is ApiException
          ? error.message
          : 'Something went wrong. Please try again.';
      if (showSpinner || _requests.isEmpty) _status = LoadStatus.failure;
    }
    _notify();
    return _error;
  }

  Future<String?> refresh() => load(showSpinner: false);

  Future<void> loadCategories() async {
    try {
      _categories = await _api.fetchCategories();
      _notify();
    } catch (_) {
      // Pilihan Material tetap "All materials".
    }
  }

  /// Request baru dikirim 400 ms setelah berhenti mengetik.
  void search(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      _filters = _copyFilters(query: query);
      load();
    });
  }

  void applyFilters(RequestFilters filters) {
    _debounceTimer?.cancel();
    final needsServer =
        filters.query.trim() != _filters.query.trim() ||
        filters.status != _filters.status;
    _filters = filters;
    // Material dan Supply tidak perlu request baru.
    if (needsServer) {
      load();
    } else {
      _notify();
    }
  }

  /// Ganti request di daftar, atau tambahkan di atas kalau belum ada.
  void upsert(WasteRequest request) {
    final index = _requests.indexWhere((r) => r.id == request.id);
    _requests = index == -1
        ? [request, ..._requests]
        : [
            for (final r in _requests) r.id == request.id ? request : r,
          ];
    if (_status != LoadStatus.ready) _status = LoadStatus.ready;
    _notify();
  }

  RequestFilters _copyFilters({required String query}) => RequestFilters(
    query: query,
    status: _filters.status,
    categoryId: _filters.categoryId,
    supply: _filters.supply,
  );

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
