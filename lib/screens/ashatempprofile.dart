// // lib/screens/asha_profile_form.dart
// import 'package:flutter/material.dart';
// import 'package:easy_localization/easy_localization.dart';
// import '../models/asha_profile.dart';
// import '../services/local_db.dart';

// class AshaProfileForm extends StatefulWidget {
//   final AshaProfile? profile;
//   const AshaProfileForm({Key? key, this.profile}) : super(key: key);

//   @override
//   State<AshaProfileForm> createState() => _AshaProfileFormState();
// }

// class _AshaProfileFormState extends State<AshaProfileForm> {
//   final _formKey = GlobalKey<FormState>();

//   late TextEditingController _nameController;
//   late TextEditingController _phoneController;
//   late TextEditingController _stateController;
//   late TextEditingController _villageController;
//   late TextEditingController _subvillageController;

//   @override
//   void initState() {
//     super.initState();
//     _nameController = TextEditingController(text: widget.profile?.name ?? '');
//     _phoneController = TextEditingController(text: widget.profile?.phone ?? '');
//     _stateController = TextEditingController(text: widget.profile?.state ?? '');
//     _villageController = TextEditingController(
//       text: widget.profile?.village ?? '',
//     );
//     _subvillageController = TextEditingController(
//       text: widget.profile?.subvillage ?? '',
//     );
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _phoneController.dispose();
//     _stateController.dispose();
//     _villageController.dispose();
//     _subvillageController.dispose();
//     super.dispose();
//   }

//   Future<void> _saveProfile() async {
//     if (!_formKey.currentState!.validate()) return;

//     final profile = AshaProfile(
//       uid:
//           widget.profile?.uid ??
//           DateTime.now().millisecondsSinceEpoch.toString(),
//       name: _nameController.text,
//       phone: _phoneController.text,
//       state: _stateController.text,
//       village: _villageController.text,
//       subvillage: _subvillageController.text,
//     );

//     await LocalDb.saveAshaProfile(profile);

//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text("asha_profile_saved".tr())));

//     Navigator.pop(context, profile);
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required String validationKey,
//     TextInputType inputType = TextInputType.text,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextFormField(
//         controller: controller,
//         keyboardType: inputType,
//         decoration: InputDecoration(
//           labelText: label.tr(),
//           border: const OutlineInputBorder(),
//         ),
//         validator: (val) =>
//             val == null || val.isEmpty ? validationKey.tr() : null,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("asha_profile_form_title".tr()),
//         backgroundColor: Colors.teal,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             children: [
//               _buildTextField(
//                 controller: _nameController,
//                 label: "asha_name",
//                 validationKey: "asha_name_required",
//               ),
//               _buildTextField(
//                 controller: _phoneController,
//                 label: "asha_phone",
//                 validationKey: "asha_phone_required",
//                 inputType: TextInputType.phone,
//               ),
//               _buildTextField(
//                 controller: _stateController,
//                 label: "asha_state",
//                 validationKey: "asha_state_required",
//               ),
//               _buildTextField(
//                 controller: _villageController,
//                 label: "asha_village",
//                 validationKey: "asha_village_required",
//               ),
//               _buildTextField(
//                 controller: _subvillageController,
//                 label: "asha_subvillage",
//                 validationKey: "asha_subvillage_required",
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 onPressed: _saveProfile,
//                 icon: const Icon(Icons.save),
//                 label: Text("save".tr()),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.teal,
//                   foregroundColor: Colors.white,
//                   minimumSize: const Size.fromHeight(50),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
