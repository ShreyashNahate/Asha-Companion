import 'package:hive/hive.dart';
import '../models/patient.dart';
import '../models/visit.dart' as visit_model;
import 'package:hive_flutter/hive_flutter.dart';
import '../models/asha_profile.dart';

class LocalDb {
  static Box<Patient>? _patientBox;
  static Box<visit_model.Visit>? _visitBox;
  static Box<AshaProfile>? _ashaBox;
  static Future<void> initHive() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(PatientAdapter());
    if (!Hive.isAdapterRegistered(1))
      Hive.registerAdapter(visit_model.VisitAdapter());
    if (!Hive.isAdapterRegistered(2))
      Hive.registerAdapter(AshaProfileAdapter());

    _patientBox = await Hive.openBox<Patient>('patients');
    _visitBox = await Hive.openBox<visit_model.Visit>('visits');
    _ashaBox = await Hive.openBox<AshaProfile>('asha_profile');
  }

  // Patients
  static List<Patient> getAllPatients() => _patientBox?.values.toList() ?? [];

  static Future<void> savePatient(Patient p) async =>
      await _patientBox!.put(p.id, p);
  static Future<void> clearAllPatients() async =>
      await _patientBox?.clear() ?? Future.value();

  // Visits
  static List<visit_model.Visit> getAllVisits() =>
      _visitBox?.values.toList() ?? [];
  static List<visit_model.Visit> getVisitsForPatient(String patientId) {
    if (_visitBox == null) return [];
    return _visitBox!.values.where((v) => v.patientId == patientId).toList();
  }

  static Future<void> saveVisit(visit_model.Visit v) async =>
      await _visitBox!.put(v.id, v);
  static Future<void> clearAllVisits() async =>
      await _visitBox?.clear() ?? Future.value();

  // Asha Profile
  static Future<void> saveAshaProfile(AshaProfile p) async =>
      await _ashaBox!.put('profile', p);
  // Get profile
  static AshaProfile? getAshaProfile() => _ashaBox?.get('profile');
  // Clear profile
  static Future<void> clearAshaProfile() async => await _ashaBox?.clear();
}
