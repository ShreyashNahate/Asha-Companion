// lib/services/auth_service.dart
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthService extends ChangeNotifier {
  User? user;
  final _db = FirebaseDatabase.instance.ref();

  AuthService() {
    _loadUser();
  }

  // Load current user on startup
  void _loadUser() {
    user = FirebaseAuth.instance.currentUser;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    user = credential.user;
    notifyListeners();
  }

  Future<void> register(String email, String password) async {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    user = credential.user;
    notifyListeners();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    user = null;
    notifyListeners();
  }

  /// Check if ASHA profile exists in Realtime Database
  Future<bool> hasAshaProfile() async {
    if (user == null) return false;
    final uid = user!.uid;

    final snapshot = await _db.child("asha_profiles/$uid").get();
    return snapshot.exists;
  }

  /// Save ASHA profile after first-time setup
  Future<void> saveAshaProfile({
    required String name,
    required String phone,
    required String state,
    required String village,
    required String subVillage,
  }) async {
    if (user == null) return;
    final uid = user!.uid;

    final profileData = {
      "uid": uid,
      "name": name,
      "phone": phone,
      "state": state,
      "village": village,
      "subVillage": subVillage,
    };

    // flat lookup for quick check
    await _db.child("asha_profiles/$uid").set(profileData);

    // full hierarchy for data storage
    await _db
        .child(
          "states/$state/villages/$village/subvillages/$subVillage/asha_workers/$uid",
        )
        .set(profileData);
  }
}
