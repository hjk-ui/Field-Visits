import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:field_visit_tracker/application/visits_controller.dart';
import 'package:field_visit_tracker/data/sync_service.dart';
import 'package:field_visit_tracker/data/visit_repository.dart';
import 'package:field_visit_tracker/domain/visit.dart';
import 'package:field_visit_tracker/presentation/today_screen.dart';

class _FailOnce implements VisitSyncService {
  bool fail = true;

  @override
  Future<void> synchronize(Visit visit) async {
    if (fail) {
      fail = false;
      throw const VisitSyncException('offline');
    }
  }
}

class _ControlledSyncService implements VisitSyncService {
  int callCount = 0;
  final Completer<void> completer = Completer<void>();

  @override
  Future<void> synchronize(Visit visit) async {
    callCount++;
    await completer.future;
  }
}

class _InMemoryVisitRepository implements VisitRepository {
  final Map<String, Visit> _store = {};

  @override
  Box<Visit> get box => throw UnimplementedError();

  @override
  List<Visit> get all =>
      _store.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> save(Visit visit) async {
    _store[visit.id] = visit;
  }

  @override
  Future<void> markSynced(Visit visit) async {
    visit.status = VisitSyncStatus.synced;
  }
}

void main() {
  late Box<Visit> box;
  late VisitRepository repository;

  setUp(() async {
    Hive.init('./test_hive');
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(VisitAdapter());
    box = await Hive.openBox<Visit>('visits_test');
    await box.clear();
    repository = VisitRepository(box);
  });

  tearDown(() async {
    await box.close();
    await Hive.close();
  });

  Visit sample({
    String id = 'v1',
    String shopName = 'Corner Shop',
    VisitSyncStatus status = VisitSyncStatus.pending,
  }) => Visit(
    id: id,
    shopName: shopName,
    outcome: VisitOutcome.interested,
    note: 'Owner wants a call',
    createdAt: DateTime.now(),
    status: status,
  );

  test('creates and persists a visit locally', () async {
    await repository.save(sample());
    expect(repository.all.single.shopName, 'Corner Shop');
    expect(repository.all.single.status, VisitSyncStatus.pending);
  });

  test('visit remains available after reopening the local box', () async {
    await repository.save(sample());
    await box.close();
    box = await Hive.openBox<Visit>('visits_test');
    repository = VisitRepository(box);
    expect(repository.all.single.note, 'Owner wants a call');
  });

  test('successful synchronization marks visit synced', () async {
    final visit = sample();
    await repository.save(visit);
    final controller = VisitsController(
      repository,
      FakeVisitSyncService(random: Random(1), failureRate: 0),
    );
    await controller.syncPending();
    expect(repository.all.single.status, VisitSyncStatus.synced);
    controller.dispose();
  });

  test(
    'failed synchronization keeps visit pending, retry updates status',
    () async {
      final visit = sample();
      await repository.save(visit);
      final service = _FailOnce();
      final controller = VisitsController(repository, service);
      await controller.syncPending();
      expect(repository.all.single.status, VisitSyncStatus.pending);
      await controller.syncPending(onlyId: visit.id);
      expect(repository.all.single.status, VisitSyncStatus.synced);
      controller.dispose();
    },
  );

  test('avoids duplicate synchronization for in-flight visits', () async {
    final visit = sample();
    await repository.save(visit);
    final service = _ControlledSyncService();
    final controller = VisitsController(repository, service);

    final firstCall = controller.syncPending();
    final secondCall = controller.syncPending();
    service.completer.complete();
    await Future.wait([firstCall, secondCall]);

    expect(service.callCount, 1);
    expect(repository.all.single.status, VisitSyncStatus.synced);
    controller.dispose();
  });

  testWidgets('TodayScreen filters visits and AddVisitScreen validates input', (
    tester,
  ) async {
    final memoryRepo = _InMemoryVisitRepository();
    await memoryRepo.save(
      sample(id: 'v1', shopName: 'Alpha Mart', status: VisitSyncStatus.pending),
    );
    await memoryRepo.save(
      sample(id: 'v2', shopName: 'Beta Bakery', status: VisitSyncStatus.synced),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(memoryRepo),
          syncServiceProvider.overrideWithValue(
            FakeVisitSyncService(random: Random(1), failureRate: 0),
          ),
          connectivityProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: const MaterialApp(home: TodayScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Today: 2 Visits'), findsOneWidget);
    expect(find.text('Alpha Mart'), findsOneWidget);
    expect(find.text('Beta Bakery'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Pending'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha Mart'), findsOneWidget);
    expect(find.text('Beta Bakery'), findsNothing);

    await tester.tap(find.text('Add Visit'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save Visit'));
    await tester.pump();
    expect(find.text('Please enter a shop name'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Gamma Grocers');
    await tester.tap(find.widgetWithText(FilledButton, 'Save Visit'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(
      memoryRepo.all.any((v) => v.shopName == 'Gamma Grocers'),
      isTrue,
    );
  });
}
