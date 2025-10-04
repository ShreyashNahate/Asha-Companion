import 'package:hive/hive.dart';

part 'visit.g.dart';

@HiveType(typeId: 1)
class Visit extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(5)
  String? createdByName; // store ASHA name for visit
  @HiveField(1)
  String patientId;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  bool synced;

  Visit({
    required this.id,
    required this.patientId,
    required this.description,
    required this.date,
    this.synced = false,
    this.createdByName,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'patientId': patientId,
    'description': description,
    'date': date.toIso8601String(),
    'synced': synced,
    'createdByName': createdByName ?? 'You',
  };
}
