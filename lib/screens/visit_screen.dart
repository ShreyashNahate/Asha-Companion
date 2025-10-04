import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/patient.dart';
import '../models/visit.dart' as visit_model;
import '../services/local_db.dart';
import 'package:uuid/uuid.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VisitScreen extends StatefulWidget {
  final Patient patient;
  const VisitScreen({super.key, required this.patient});

  @override
  State<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends State<VisitScreen> {
  List<visit_model.Visit> visits = [];

  // 🎤 Speech
  late stt.SpeechToText _speech;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
    _loadVisits();
  }

  Future<void> _initSpeech() async {
    bool available = await _speech.initialize();
    if (!available) {
      print("Speech recognition not available");
    }
  }

  void _loadVisits() {
    visits = LocalDb.getVisitsForPatient(widget.patient.id);
    setState(() {});
  }

  Future<void> _listen(TextEditingController controller) async {
    if (!_isListening) {
      _isListening = true;
      await _speech.listen(
        onResult: (val) {
          controller.text = val.recognizedWords;
        },
      );
      await Future.delayed(const Duration(seconds: 5));
      _speech.stop();
      _isListening = false;
    }
  }

  Future<void> _showVisitDialog({visit_model.Visit? visit}) async {
    final controller = TextEditingController(text: visit?.description ?? '');
    final profile = await LocalDb.getAshaProfile();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(visit == null ? 'add_visit'.tr() : 'edit_visit'.tr()),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'description'.tr(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.mic, color: Colors.teal),
              onPressed: () => _listen(controller),
            ),
            filled: true,
            fillColor: Colors.teal.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              final desc = controller.text.trim();
              if (desc.isEmpty) return;

              if (visit == null) {
                final v = visit_model.Visit(
                  id: const Uuid().v4(),
                  patientId: widget.patient.id,
                  description: desc,
                  date: DateTime.now(),
                  createdByName: profile?.name ?? 'You',
                );
                await LocalDb.saveVisit(v);
              } else {
                visit.description = desc;
                await LocalDb.saveVisit(visit);
              }
              Navigator.pop(ctx);
              _loadVisits();
            },
            child: Text('save'.tr()),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteVisit(visit_model.Visit visit) async {
    await visit.delete();
    _loadVisits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${'visits'.tr()} - ${widget.patient.name}'),
        backgroundColor: Colors.teal,
      ),
      body: visits.isEmpty
          ? Center(
              child: Text(
                'no_visits'.tr(),
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: visits.length,
              itemBuilder: (ctx, i) {
                final v = visits[i];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    title: Text(
                      v.description,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(DateFormat('yyyy-MM-dd – kk:mm').format(v.date)),
                        Text('${'added_by'.tr()}: ${v.createdByName ?? 'You'}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => _showVisitDialog(visit: v),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteVisit(v),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showVisitDialog(),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add),
        tooltip: 'add_visit'.tr(),
      ),
    );
  }
}
