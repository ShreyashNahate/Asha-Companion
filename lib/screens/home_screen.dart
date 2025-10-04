import 'package:asha/screens/asha_chatbot_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/local_db.dart';
import '../services/sync_service.dart';
import '../models/patient.dart' as patient_model;
import 'patient_form.dart';
import 'visit_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt; // 🎤 added

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<patient_model.Patient> patients = [];
  bool _loadingPatients = false;
  bool _loadingAll = false;

  // 🌐 Voice recognition
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _lastWords = '';

  @override
  void initState() {
    super.initState();
    _loadPatients();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  void _loadPatients() {
    patients = LocalDb.getAllPatients();
    setState(() {});
  }

  Future<void> _initSpeech() async {
    bool available = await _speech.initialize();
    if (!available) {
      print("Speech recognition not available");
    }
  }

  void _startListening() async {
    if (!_isListening) {
      _isListening = true;
      await _speech.listen(
        onResult: (val) {
          _lastWords = val.recognizedWords.toLowerCase();
        },
      );
      await Future.delayed(const Duration(seconds: 5)); // listen 5 sec
      _speech.stop();
      _isListening = false;
      _processVoiceCommand(_lastWords);
    }
  }

  void _processVoiceCommand(String command) async {
    final sync = Provider.of<SyncService>(context, listen: false);

    if (command.contains('add patient')) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PatientForm()),
      );
      _loadPatients();
    } else if (command.contains('add visit')) {
      if (patients.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('no_patients'.tr())));
        return;
      }
      // For simplicity, select first patient for visit
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VisitScreen(patient: patients[0])),
      );
      _loadPatients();
    } else if (command.contains('sync all')) {
      _syncAll(sync);
    } else if (command.contains('fetch all')) {
      _fetchAllPatients(sync);
    } else if (command.contains('clear data')) {
      _clearLocalData();
    } else if (command.contains('chat') && command.contains('bot')) {
      // 🎤 FLEXIBLE VOICE COMMAND
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AshaChatbotScreen(
            ashaUid: "", // replace with actual UID
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Command not recognized')));
    }
  }

  /// 🌐 Language Selection Dialog
  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("select_language".tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text("English"),
              onTap: () {
                context.setLocale(const Locale('en', 'US'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text("मराठी"),
              onTap: () {
                context.setLocale(const Locale('mr', 'IN'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text("हिंदी"),
              onTap: () {
                context.setLocale(const Locale('hi', 'IN'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _clearLocalData() async {
    await LocalDb.clearAllPatients();
    await LocalDb.clearAllVisits();
    _loadPatients();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('clear_data'.tr())));
  }

  Future<void> _syncAll(SyncService sync) async {
    setState(() => _loadingAll = true);
    try {
      await sync.syncAllPatients();
      await sync.syncAllVisits();
      _loadPatients();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('sync_all'.tr())));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Sync failed: $e')));
    } finally {
      setState(() => _loadingAll = false);
    }
  }

  Future<void> _fetchAllPatients(SyncService sync) async {
    setState(() => _loadingPatients = true);
    try {
      await sync.fetchAllPatients();
      _loadPatients();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('fetch_all'.tr())));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Fetch failed: $e')));
    } finally {
      setState(() => _loadingPatients = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sync = Provider.of<SyncService>(context);
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Text('title'.tr()),
        backgroundColor: Colors.teal,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.chat_bubble_outline),
          //   tooltip: "Open Health Chatbot",
          //   onPressed: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (context) => const AshaChatbotScreen(
          //           ashaUid: "", // replace with actual UID
          //         ),
          //       ),
          //     );
          //   },
          // ),
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () => _showLanguageDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.mic),
            onPressed: _startListening, // 🎤 voice command
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // SYNC + FETCH + CLEAR BUTTONS
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: _loadingAll
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.cloud_upload),
                    label: Text('sync_all'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(45),
                    ),
                    onPressed: _loadingAll ? null : () => _syncAll(sync),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: _loadingPatients
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download),
                    label: Text('fetch_all'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(45),
                    ),
                    onPressed: _loadingPatients
                        ? null
                        : () => _fetchAllPatients(sync),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.delete_forever),
                    label: Text('clear_data'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(45),
                    ),
                    onPressed: _clearLocalData,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // PATIENT GRID
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => _loadPatients(),
                child: patients.isEmpty
                    ? Center(
                        child: Text(
                          'no_patients'.tr(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: Colors.black54,
                          ),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: width > 600 ? 2 : 1,
                          childAspectRatio: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                        itemCount: patients.length,
                        itemBuilder: (ctx, i) {
                          final p = patients[i];
                          final syncedColor = p.synced
                              ? Colors.green
                              : Colors.orange;

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 4,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: Colors.teal.shade100,
                                    child: const Icon(
                                      Icons.person,
                                      color: Colors.teal,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          p.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          'Phone: ${p.phone} • Age: ${p.age}',
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                        Text(
                                          'Visits: ${LocalDb.getVisitsForPatient(p.id).length} • Added by: ${p.ashaName ?? 'You'}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: syncedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.blue,
                                        ),
                                        onPressed: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  PatientForm(patient: p),
                                            ),
                                          );
                                          _loadPatients();
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add_box,
                                          color: Colors.teal,
                                        ),
                                        onPressed: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  VisitScreen(patient: p),
                                            ),
                                          );
                                          _loadPatients();
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: Text('add_patient'.tr()),
        icon: const Icon(Icons.person_add),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PatientForm()),
          );
          _loadPatients();
        },
      ),
    );
  }
}
