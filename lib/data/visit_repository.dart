import 'package:hive/hive.dart';

import '../domain/visit.dart';

class VisitRepository {
  VisitRepository(this.box);
  final Box<Visit> box;
  List<Visit> get all =>
      box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  Future<void> save(Visit visit) => box.put(visit.id, visit);
  Future<void> markSynced(Visit visit) async {
    visit.status = VisitSyncStatus.synced;
    await visit.save();
  }
}
