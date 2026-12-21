import 'dart:math';

import '../domain/visit.dart';

abstract interface class VisitSyncService {
  Future<void> synchronize(Visit visit);
}

class FakeVisitSyncService implements VisitSyncService {
  FakeVisitSyncService({Random? random, this.failureRate = .25})
    : _random = random ?? Random();
  final Random _random;
  final double failureRate;
  @override
  Future<void> synchronize(Visit visit) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (_random.nextDouble() < failureRate) {
      throw const VisitSyncException('Temporary network issue.');
    }
  }
}

class VisitSyncException implements Exception {
  const VisitSyncException(this.message);
  final String message;
  @override
  String toString() => message;
}
