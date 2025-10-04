import 'package:flutter/material.dart';

class AshaProfileForm extends StatefulWidget {
  const AshaProfileForm({super.key});

  @override
  State<AshaProfileForm> createState() => _AshaProfileFormState();
}

class _AshaProfileFormState extends State<AshaProfileForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _uidController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _villageController = TextEditingController();
  final TextEditingController _subVillageController = TextEditingController();

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Example: Print values, replace with Firebase or local DB saving
      print("ASHA Name: ${_nameController.text}");
      print("UID: ${_uidController.text}");
      print("State: ${_stateController.text}");
      print("Village: ${_villageController.text}");
      print("Sub-Village: ${_subVillageController.text}");

      // Clear form after submission
      _nameController.clear();
      _uidController.clear();
      _stateController.clear();
      _villageController.clear();
      _subVillageController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ASHA profile submitted successfully!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ASHA Profile Form"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "ASHA Name"),
                  validator: (value) =>
                      value == null || value.isEmpty ? "Enter ASHA Name" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _uidController,
                  decoration: const InputDecoration(labelText: "UID"),
                  validator: (value) =>
                      value == null || value.isEmpty ? "Enter UID" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stateController,
                  decoration: const InputDecoration(labelText: "State"),
                  validator: (value) =>
                      value == null || value.isEmpty ? "Enter State" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _villageController,
                  decoration: const InputDecoration(labelText: "Village/Town"),
                  validator: (value) => value == null || value.isEmpty
                      ? "Enter Village/Town"
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _subVillageController,
                  decoration: const InputDecoration(labelText: "Sub-Village"),
                  validator: (value) => value == null || value.isEmpty
                      ? "Enter Sub-Village"
                      : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  child: const Text("Submit"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
