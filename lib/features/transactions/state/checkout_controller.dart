import 'package:flutter/foundation.dart';

import '../data/order_detail.dart';
import '../data/ready_bundle.dart';
import '../data/transactions_api.dart';
import 'orders_controller.dart';

class CheckoutController extends ChangeNotifier {
  CheckoutController(this._api);

  final TransactionsApi _api;

  LoadState _state = LoadState.loading;
  String? _error;
  CheckoutOptions? _options;
  int? _selectedId;
  bool _submitting = false;
  Map<String, String> _fieldErrors = const {};
  OrderDetail? _created;
  bool _disposed = false;

  LoadState get state => _state;
  String? get error => _error;
  List<ReadyBundle> get bundles => _options?.bundles ?? const [];
  String get defaultAddress => _options?.defaultAddress ?? '';
  bool get submitting => _submitting;
  Map<String, String> get fieldErrors => _fieldErrors;
  OrderDetail? get created => _created;

  ReadyBundle? get selected {
    for (final bundle in bundles) {
      if (bundle.id == _selectedId) return bundle;
    }
    return null;
  }

  Future<void> load() async {
    _state = LoadState.loading;
    _error = null;
    _notify();
    try {
      _options = await _api.fetchCheckoutOptions();
      _selectedId = bundles.isEmpty ? null : bundles.first.id;
      _state = LoadState.ready;
    } catch (error) {
      _error = errorText(error);
      _state = LoadState.failure;
    }
    _notify();
  }

  void select(int? bundleId) {
    _selectedId = bundleId;
    _notify();
  }

  /// Pesan error server untuk field ini hilang setelah field diubah.
  void clearFieldError(String field) {
    if (!_fieldErrors.containsKey(field)) return;
    _fieldErrors = Map.of(_fieldErrors)..remove(field);
  }

  void clearFieldErrors() {
    _fieldErrors = const {};
  }

  /// Mengembalikan pesan error, atau null kalau pesanan berhasil dibuat.
  Future<String?> submit({
    required String deliveryAddress,
    DateTime? requestedDate,
    String notes = '',
  }) async {
    final bundle = selected;
    if (bundle == null || _submitting) return null;
    _submitting = true;
    _fieldErrors = const {};
    _notify();
    try {
      _created = await _api.checkoutBundle(
        bundle.id,
        deliveryAddress: deliveryAddress,
        requestedDate: requestedDate,
        notes: notes,
      );
      return null;
    } on FieldErrorsException catch (error) {
      _fieldErrors = error.fieldErrors;
      return error.message;
    } catch (error) {
      return errorText(error);
    } finally {
      _submitting = false;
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
