import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Visit extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String shopName;
  @HiveField(2)
  final VisitOutcome outcome;
  @HiveField(3)
  final String note;
  @HiveField(4)
  final DateTime createdAt;
  @HiveField(5)
  VisitSyncStatus status;

  Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    this.status = VisitSyncStatus.pending,
  });
}

enum VisitOutcome { interested, notInterested, followUpRequired }

enum VisitSyncStatus { pending, synced }

class VisitAdapter extends TypeAdapter<Visit> {
  @override
  final int typeId = 0;
  @override
  Visit read(BinaryReader reader) => Visit(
    id: reader.readString(),
    shopName: reader.readString(),
    outcome: VisitOutcome.values[reader.readByte()],
    note: reader.readString(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    status: VisitSyncStatus.values[reader.readByte()],
  );
  @override
  void write(BinaryWriter writer, Visit obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.shopName)
      ..writeByte(obj.outcome.index)
      ..writeString(obj.note)
      ..writeInt(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(obj.status.index);
  }
}
