// lib/services/sync_service.dart
import 'package:asha/models/visit.dart' as visit_model;
import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import 'local_db.dart';
import '../models/patient.dart' as patient_model;
import '../models/asha_profile.dart';

class SyncService extends ChangeNotifier {
  String lastPatientSync = '';
  String lastVisitSync = '';
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // ---------------- Helper ----------------
  DatabaseReference? _ashaRef(AshaProfile? profile) {
    if (profile == null) return null;
    return _db.ref(
      "states/${profile.state}/villages/${profile.village}/subvillages/${profile.subvillage}/asha_workers/${profile.uid}",
    );
  }

  // ---------------- Patient Sync ----------------
  Future<void> syncAllPatients() async {
    final profile = LocalDb.getAshaProfile();
    final ashaRef = _ashaRef(profile);
    if (ashaRef == null) throw Exception('ASHA profile not found locally.');

    final patients = LocalDb.getAllPatients();
    for (var p in patients) {
      final patientRef = ashaRef.child("patients/${p.id}");
      await patientRef.set({
        'id': p.id,
        'name': p.name,
        'phone': p.phone,
        'age': p.age,
        'gender': p.gender,
        'synced': true,
        'updatedAt': p.updatedAt.toIso8601String(),
        'ashaUid': profile?.uid ?? '',
        'ashaName': profile?.name ?? 'Unknown',
      });

      p.synced = true;
      p.ashaName = profile?.name ?? 'Unknown';
      await LocalDb.savePatient(p);
    }

    lastPatientSync = DateTime.now().toIso8601String();
    notifyListeners();
  }

  Future<void> fetchAllPatients() async {
    final profile = LocalDb.getAshaProfile();
    final ashaRef = _ashaRef(profile);
    if (ashaRef == null) throw Exception('ASHA profile not found locally.');

    try {
      final snapshot = await ashaRef.child("patients").get();
      if (snapshot.exists) {
        final patientsMap = Map<String, dynamic>.from(snapshot.value as Map);
        for (var entry in patientsMap.entries) {
          final data = Map<String, dynamic>.from(entry.value ?? {});
          final patientId = data['id']?.toString() ?? entry.key.toString();

          final patient = patient_model.Patient(
            id: patientId,
            name: data['name'] ?? '',
            phone: data['phone'] ?? '',
            age: (data['age'] is int)
                ? data['age']
                : int.tryParse('${data['age']}') ?? 0,
            gender: data['gender'] ?? '',
            synced: true,
            updatedAt:
                DateTime.tryParse(data['updatedAt'] ?? '') ?? DateTime.now(),
            ashaName: data['ashaName'] ?? profile?.name ?? 'Unknown',
          );

          await LocalDb.savePatient(patient);

          // Fetch visits safely
          final visitSnap = await ashaRef
              .child("patients/$patientId/visits")
              .get();
          if (visitSnap.exists) {
            final visitsMap = Map<String, dynamic>.from(
              visitSnap.value as Map? ?? {},
            );
            for (var vEntry in visitsMap.entries) {
              final vData = Map<String, dynamic>.from(vEntry.value ?? {});
              final visitId = vData['id']?.toString() ?? vEntry.key.toString();
              final visit = visit_model.Visit(
                id: visitId,
                patientId: vData['patientId']?.toString() ?? patientId,
                description: vData['description'] ?? '',
                date: DateTime.tryParse(vData['date'] ?? '') ?? DateTime.now(),
                synced: true,
                createdByName: vData['createdByName'] ?? profile?.name,
              );
              await LocalDb.saveVisit(visit);
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching patients: $e');
    }

    lastPatientSync = DateTime.now().toIso8601String();
    notifyListeners();
  }

  // ---------------- Visit Sync ----------------
  Future<void> syncAllVisits() async {
    final profile = LocalDb.getAshaProfile();
    final ashaRef = _ashaRef(profile);
    if (ashaRef == null) throw Exception('ASHA profile not found locally.');

    final visits = LocalDb.getAllVisits();
    for (var v in visits) {
      final visitRef = ashaRef.child("patients/${v.patientId}/visits/${v.id}");
      await visitRef.set({
        'id': v.id,
        'patientId': v.patientId,
        'description': v.description,
        'date': v.date.toIso8601String(),
        'synced': true,
        'createdBy': profile?.uid ?? '',
        'createdByName': profile?.name ?? 'Unknown',
      });

      v.synced = true;
      await LocalDb.saveVisit(v);
    }

    lastVisitSync = DateTime.now().toIso8601String();
    notifyListeners();
  }

  // ---------------- Admin Helpers ----------------
  Future<List<String>> fetchAllStates() async {
    final snap = await _db.ref("states").get();
    if (!snap.exists) return [];
    final statesMap = Map<String, dynamic>.from(snap.value as Map);
    return statesMap.keys.map((k) => k.toString()).toList();
  }

  Future<List<String>> fetchVillages(String stateId) async {
    final snap = await _db.ref("states/$stateId/villages").get();
    if (!snap.exists) return [];
    final map = Map<String, dynamic>.from(snap.value as Map? ?? {});
    return map.keys.map((k) => k.toString()).toList();
  }

  Future<List<String>> fetchSubvillages(
    String stateId,
    String villageId,
  ) async {
    final snap = await _db
        .ref("states/$stateId/villages/$villageId/subvillages")
        .get();
    if (!snap.exists) return [];
    final map = Map<String, dynamic>.from(snap.value as Map? ?? {});
    return map.keys.map((k) => k.toString()).toList();
  }

  Future<List<Map<String, dynamic>>> fetchAshaWorkers(
    String stateId,
    String villageId,
    String subvillageId,
  ) async {
    final snap = await _db
        .ref(
          "states/$stateId/villages/$villageId/subvillages/$subvillageId/asha_workers",
        )
        .get();
    if (!snap.exists) return [];
    final map = Map<String, dynamic>.from(snap.value as Map? ?? {});

    return map.entries.map((e) {
      final worker = Map<String, dynamic>.from(e.value ?? {});
      final profile = Map<String, dynamic>.from(worker['profile'] ?? {});
      return {'uid': e.key.toString(), 'profile': profile, 'data': worker};
    }).toList();
  }

  Future<List<Map<String, dynamic>>> fetchPatientsForAsha(
    String stateId,
    String villageId,
    String subvillageId,
    String ashaUid,
  ) async {
    final snap = await _db
        .ref(
          "states/$stateId/villages/$villageId/subvillages/$subvillageId/asha_workers/$ashaUid/patients",
        )
        .get();
    if (!snap.exists) return [];
    final map = Map<String, dynamic>.from(snap.value as Map? ?? {});
    return map.entries
        .map(
          (e) => {
            'id': e.key.toString(),
            'data': Map<String, dynamic>.from(e.value ?? {}),
          },
        )
        .toList();
  }

  Future<List<Map<String, dynamic>>> fetchVisitsForPatient(
    String stateId,
    String villageId,
    String subvillageId,
    String ashaUid,
    String patientId,
  ) async {
    final snap = await _db
        .ref(
          "states/$stateId/villages/$villageId/subvillages/$subvillageId/asha_workers/$ashaUid/patients/$patientId/visits",
        )
        .get();
    if (!snap.exists) return [];
    final map = Map<String, dynamic>.from(snap.value as Map? ?? {});
    return map.entries
        .map(
          (e) => {
            'id': e.key.toString(),
            'data': Map<String, dynamic>.from(e.value ?? {}),
          },
        )
        .toList();
  }
}
