import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sync_service.dart';
import '../data/visit_repository.dart';
import '../domain/visit.dart';

final repositoryProvider = Provider<VisitRepository>(
  (ref) => throw UnimplementedError(),
);

final syncServiceProvider = Provider<VisitSyncService>(
  (ref) => FakeVisitSyncService(),
);

final connectivityProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  final initial = await connectivity.checkConnectivity();
  yield !initial.contains(ConnectivityResult.none);
  yield* connectivity.onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  );
});

final visitsProvider =
    StateNotifierProvider<VisitsController, AsyncValue<List<Visit>>>(
      (ref) => VisitsController(
        ref.watch(repositoryProvider),
        ref.watch(syncServiceProvider),
      )..load(),
    );

class SyncResult {
  const SyncResult({required this.syncedCount, required this.failedCount});

  final int syncedCount;
  final int failedCount;

  bool get hasFailures => failedCount > 0;
}

class VisitsController extends StateNotifier<AsyncValue<List<Visit>>> {
  VisitsController(this.repository, this.syncService)
    : super(const AsyncLoading());

  final VisitRepository repository;
  final VisitSyncService syncService;
  final Set<String> _inFlight = {};

  bool isSyncing(String visitId) => _inFlight.contains(visitId);
  bool get isAnySyncing => _inFlight.isNotEmpty;

  void load() => state = AsyncData(repository.all);

  Future<void> add(Visit visit) async {
    await repository.save(visit);
    load();
  }

  Future<SyncResult> syncPending({String? onlyId}) async {
    final visits = repository.all
        .where(
          (v) =>
              v.status == VisitSyncStatus.pending &&
              (onlyId == null || v.id == onlyId) &&
              !_inFlight.contains(v.id),
        )
        .toList();

    var syncedCount = 0;
    var failedCount = 0;

    for (final visit in visits) {
      _inFlight.add(visit.id);
      load();
      try {
        await syncService.synchronize(visit);
        await repository.markSynced(visit);
        syncedCount++;
      } catch (_) {
        failedCount++;
        /* Keep the locally saved visit pending for a later retry. */
      } finally {
        _inFlight.remove(visit.id);
        load();
      }
    }

    return SyncResult(syncedCount: syncedCount, failedCount: failedCount);
  }
}
