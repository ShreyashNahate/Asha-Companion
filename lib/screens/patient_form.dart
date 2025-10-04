import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/local_db.dart';
import 'package:uuid/uuid.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class PatientForm extends StatefulWidget {
  final Patient? patient;
  const PatientForm({super.key, this.patient});

  @override
  State<PatientForm> createState() => _PatientFormState();
}

class _PatientFormState extends State<PatientForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name, _phone, _age;

  // 🎤 Voice recognition
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _lastWords = '';
  bool _speechAvailable = false;

  // Dropdown value for Gender
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    print("[DEBUG] PatientForm initState called");

    _name = TextEditingController(text: widget.patient?.name ?? '');
    _phone = TextEditingController(text: widget.patient?.phone ?? '');
    _age = TextEditingController(text: widget.patient?.age.toString() ?? '');

    _selectedGender = widget.patient?.gender ?? "Male";

    _speech = stt.SpeechToText();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    print("[DEBUG] Initializing speech...");
    try {
      bool available = await _speech.initialize(
        onStatus: (status) => print("[DEBUG] Speech status: $status"),
        onError: (error) => print("[DEBUG] Speech error: $error"),
      );
      _speechAvailable = available;
      print("[DEBUG] Speech available: $_speechAvailable");
    } catch (e) {
      print("[ERROR] Exception during speech initialization: $e");
    }
  }

  Future<void> _listen(
    TextEditingController controller, {
    bool isPhone = false,
  }) async {
    print("[DEBUG] _listen called for ${isPhone ? "phone" : "field"}");
    if (!_speechAvailable) {
      print("[DEBUG] Speech not available, cannot listen");
      return;
    }
    if (_isListening) {
      print("[DEBUG] Already listening, skipping...");
      return;
    }

    setState(() => _isListening = true);
    _lastWords = '';
    print("[DEBUG] Starting speech listening...");

    try {
      _speech.listen(
        onResult: (val) {
          setState(() {
            _lastWords = val.recognizedWords;

            if (isPhone) {
              // Remove all spaces from spoken phone number
              controller.text = _lastWords.replaceAll(" ", "");
            } else {
              controller.text = _lastWords;
            }
          });
          print("[DEBUG] Recognized: $_lastWords");
        },
        listenMode: stt.ListenMode.dictation,
        partialResults: true,
        localeId: 'en_US',
      );

      // Stop after 7 seconds
      Future.delayed(const Duration(seconds: 7), () {
        if (_isListening) {
          _speech.stop();
          setState(() => _isListening = false);
          print("[DEBUG] Listening stopped, final: $_lastWords");
        }
      });
    } catch (e) {
      print("[ERROR] Exception during listening: $e");
      setState(() => _isListening = false);
    }
  }

  Future<void> _save() async {
    print("[DEBUG] Save button pressed");
    if (!_formKey.currentState!.validate()) {
      print("[DEBUG] Form validation failed");
      return;
    }

    final profile = await LocalDb.getAshaProfile();

    final p =
        widget.patient ??
        Patient(
          id: const Uuid().v4(),
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          age: int.parse(_age.text.trim()),
          gender: _selectedGender ?? "Rather not say",
          ashaName: profile?.name ?? 'You',
        );

    p.name = _name.text.trim();
    p.phone = _phone.text.trim();
    p.age = int.parse(_age.text.trim());
    p.gender = _selectedGender ?? "Rather not say";
    p.ashaName ??= profile?.name ?? 'You';

    await LocalDb.savePatient(p);
    print(
      "[DEBUG] Patient saved: ${p.name}, ${p.phone}, ${p.age}, ${p.gender}",
    );
    if (mounted) Navigator.pop(context);
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    bool voice = false,
    TextEditingController? controller,
    bool isPhone = false,
  }) {
    return InputDecoration(
      labelText: label.tr(),
      prefixIcon: Icon(icon, color: Colors.teal),
      suffixIcon: voice
          ? IconButton(
              icon: Icon(
                _isListening ? Icons.mic_none : Icons.mic,
                color: Colors.teal,
              ),
              onPressed: () {
                print("[DEBUG] Voice icon pressed for $label");
                _listen(controller!, isPhone: isPhone);
              },
            )
          : null,
      filled: true,
      fillColor: Colors.teal.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _age.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("[DEBUG] Building PatientForm UI");

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(
              widget.patient == null ? 'add_patient'.tr() : 'edit_patient'.tr(),
            ),
            backgroundColor: Colors.teal,
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Name
                  TextFormField(
                    controller: _name,
                    decoration: _inputDecoration(
                      'name',
                      Icons.person,
                      voice: true,
                      controller: _name,
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'enter_name'.tr() : null,
                  ),
                  const SizedBox(height: 16),

                  // Phone (with no spaces from speech)
                  TextFormField(
                    controller: _phone,
                    decoration: _inputDecoration(
                      'phone',
                      Icons.phone,
                      voice: true,
                      controller: _phone,
                      isPhone: true,
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'enter_phone'.tr() : null,
                  ),
                  const SizedBox(height: 16),

                  // Age
                  TextFormField(
                    controller: _age,
                    decoration: _inputDecoration(
                      'age',
                      Icons.cake,
                      voice: true,
                      controller: _age,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'enter_age'.tr() : null,
                  ),
                  const SizedBox(height: 16),

                  // Gender Dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedGender,
                    decoration: _inputDecoration('gender', Icons.wc),
                    items: const [
                      DropdownMenuItem(value: "Male", child: Text("Male")),
                      DropdownMenuItem(value: "Female", child: Text("Female")),
                      DropdownMenuItem(
                        value: "Rather not say",
                        child: Text("Rather not say"),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedGender = val);
                      print("[DEBUG] Gender selected: $_selectedGender");
                    },
                    validator: (v) =>
                        v == null || v.isEmpty ? 'enter_gender'.tr() : null,
                  ),

                  const SizedBox(height: 150),

                  // Save button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.teal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                    onPressed: _save,
                    child: Text('save'.tr()),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Recording overlay
        if (_isListening)
          Positioned(
            bottom: 20,
            left: 50,
            right: 50,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.mic, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Recording...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
