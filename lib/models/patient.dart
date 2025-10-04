import 'package:hive/hive.dart';
import 'visit.dart';

part 'patient.g.dart';

@HiveType(typeId: 0)
class Patient extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String phone;

  @HiveField(3)
  int age;

  @HiveField(4)
  String gender;

  @HiveField(5)
  bool synced;

  @HiveField(6)
  List<Visit> visits; // directly using Visit

  @HiveField(7)
  DateTime updatedAt;

  @HiveField(8)
  String? ashaName; // <- added field

  Patient({
    required this.id,
    required this.name,
    required this.phone,
    required this.age,
    required this.gender,
    this.synced = false,
    this.visits = const [],
    DateTime? updatedAt,
    this.ashaName,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory Patient.sample() => Patient(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    name: 'Sample Patient',
    phone: '1234567890',
    age: 30,
    gender: 'Male',
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'age': age,
    'gender': gender,
    'synced': synced,
    'updatedAt': updatedAt.toIso8601String(),
    'ashaName': ashaName,
    'visits': visits.map((v) => v.toMap()).toList(),
  };
}
