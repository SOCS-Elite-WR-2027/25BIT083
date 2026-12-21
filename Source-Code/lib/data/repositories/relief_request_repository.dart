import "../storage_service.dart";
import "../../models/relief_request.dart";

class ReliefRequestRepository {
  static const key = "relief_requests_v1";
  final StorageService _storage;
  ReliefRequestRepository(this._storage);

  Future<List<ReliefRequest>> list() async {
    final rows = await _storage.readJsonList(key);
    final items = <ReliefRequest>[];
    for (final row in rows) {
      try {
        items.add(ReliefRequest.fromMap(row));
      } catch (_) {
        // skip malformed row
      }
    }
    return items;
  }

  Future<void> saveAll(List<ReliefRequest> items) async {
    await _storage.writeJsonList(key, items.map((e) => e.toMap()).toList());
  }

  Future<void> upsert(ReliefRequest item) async {
    final items = await list();
    final idx = items.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      items[idx] = item;
    } else {
      items.add(item);
    }
    await saveAll(items);
  }

  Future<void> updateStatus(String id, RequestStatus status) async {
    final items = await list();
    final idx = items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    items[idx] = items[idx].copyWith(status: status);
    await saveAll(items);
  }
}
