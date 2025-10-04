// lib/models/asha_profile.dart
import 'package:hive/hive.dart';

part 'asha_profile.g.dart';

@HiveType(typeId: 2)
class AshaProfile {
  @HiveField(0)
  String uid;

  @HiveField(1)
  String name;

  @HiveField(2)
  String phone;

  @HiveField(3)
  String state;

  @HiveField(4)
  String village;

  @HiveField(5)
  String subvillage;

  AshaProfile({
    required this.uid,
    required this.name,
    required this.phone,
    required this.state,
    required this.village,
    required this.subvillage,
  });

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'phone': phone,
    'state': state,
    'village': village,
    'subvillage': subvillage,
  };

  factory AshaProfile.fromMap(Map<String, dynamic> m) => AshaProfile(
    uid: m['uid'],
    name: m['name'],
    phone: m['phone'],
    state: m['state'],
    village: m['village'],
    subvillage: m['subvillage'],
  );
}
