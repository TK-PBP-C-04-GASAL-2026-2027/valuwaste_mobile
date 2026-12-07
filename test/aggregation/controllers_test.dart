import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:valuwaste_mobile/core/network/api_client.dart';
import 'package:valuwaste_mobile/features/aggregation/data/request_detail.dart';
import 'package:valuwaste_mobile/features/aggregation/data/request_filters.dart';
import 'package:valuwaste_mobile/features/aggregation/data/waste_request.dart';
import 'package:valuwaste_mobile/features/aggregation/state/request_detail_controller.dart';
import 'package:valuwaste_mobile/features/aggregation/state/requests_controller.dart';

import 'fixtures.dart';

void main() {
  group('RequestsController', () {
    // testWidgets dipakai supaya waktu bisa dimajukan dengan pump().
    testWidgets('search waits until typing stops (debounce)', (tester) async {
      final api = FakeAggregationApi()..requests = [wasteRequest()];
      final controller = RequestsController(api);
      addTearDown(controller.dispose);

      controller.search('p');
      controller.search('pe');
      controller.search('pet');
      await tester.pump(const Duration(milliseconds: 399));
      expect(api.calls, isEmpty);

      await tester.pump(const Duration(milliseconds: 1));
      expect(api.calls, ['list:pet']);
      expect(controller.status, LoadStatus.ready);
      expect(controller.filters.query, 'pet');
    });

    test('material filter runs on the phone without a new request', () async {
      final api = FakeAggregationApi()
        ..requests = [
          wasteRequest(id: 1),
          wasteRequest(id: 2, category: 2, categoryName: 'Paper'),
        ];
      final controller = RequestsController(api);
      addTearDown(controller.dispose);

      await controller.load();
      controller.applyFilters(const RequestFilters(categoryId: 2));

      expect(api.calls, ['list:']);
      expect(controller.visibleRequests.map((r) => r.id), [2]);
    });

    test('shows the server message when loading fails', () async {
      final controller = RequestsController(_FailingApi());
      addTearDown(controller.dispose);

      final error = await controller.load();

      expect(error, 'Authentication credentials were not provided.');
      expect(controller.status, LoadStatus.failure);
    });

    test('upsert adds new requests on top and replaces existing ones', () async {
      final api = FakeAggregationApi()..requests = [wasteRequest(id: 1)];
      final controller = RequestsController(api);
      addTearDown(controller.dispose);
      await controller.load();

      controller.upsert(wasteRequest(id: 2, title: 'Cardboard'));
      controller.upsert(
        wasteRequest(id: 1).copyWith(status: WasteRequest.statusCancelled),
      );

      expect(controller.visibleRequests.map((r) => r.id), [2, 1]);
      expect(controller.visibleRequests.last.statusLabel, 'Cancelled');
    });
  });

  group('RequestDetailController', () {
    test('remove is optimistic and rolls back if the server refuses', () async {
      final api = FakeAggregationApi()
        ..detail = RequestDetail.fromJson(detailJson());
      final changed = <WasteRequest>[];
      final controller = RequestDetailController(
        api,
        1,
        onChanged: changed.add,
      );
      addTearDown(controller.dispose);
      await controller.load();

      final server = Completer<RequestDetail>();
      api.pending = server;
      final item = controller.detail!.bundle!.items.first;
      final result = controller.removeItem(item);

      expect(controller.detail!.bundle!.items.map((i) => i.id), [12]);
      expect(controller.busy, isTrue);

      server.completeError(const ApiException('This listing is locked.'));

      expect(await result, 'This listing is locked.');
      expect(controller.detail!.bundle!.items.map((i) => i.id), [11, 12]);
      expect(controller.busy, isFalse);
      expect(changed.last.fulfillmentPercent, 75);
    });

    test('cancel keeps the server answer when it succeeds', () async {
      final cancelled = RequestDetail.fromJson(detailJson()).asCancelled();
      final api = FakeAggregationApi()
        ..detail = RequestDetail.fromJson(detailJson());
      final controller = RequestDetailController(api, 1);
      addTearDown(controller.dispose);
      await controller.load();

      api.detail = cancelled;
      final error = await controller.cancelRequest();

      expect(error, isNull);
      expect(api.calls.last, 'cancel:1');
      expect(controller.detail!.request.status, WasteRequest.statusCancelled);
    });
  });
}

class _FailingApi extends FakeAggregationApi {
  @override
  Future<List<WasteRequest>> fetchRequests({
    RequestFilters filters = const RequestFilters(),
  }) async {
    throw const ApiException('Authentication credentials were not provided.');
  }
}
