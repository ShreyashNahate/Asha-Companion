// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../services/sync_service.dart';

// class AdminPanel extends StatefulWidget {
//   const AdminPanel({super.key});

//   @override
//   State<AdminPanel> createState() => _AdminPanelState();
// }

// class _AdminPanelState extends State<AdminPanel> {
//   String? selectedState;
//   String? selectedVillage;
//   String? selectedSubvillage;
//   String? selectedAshaUid;

//   List<String> states = [];
//   List<String> villages = [];
//   List<String> subvillages = [];
//   List<Map<String, dynamic>> ashaWorkers = [];
//   List<Map<String, dynamic>> patients = [];

//   bool _loading = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadStates();
//   }

//   Future<void> _loadStates() async {
//     setState(() => _loading = true);
//     final sync = Provider.of<SyncService>(context, listen: false);
//     states = await sync.fetchAllStates();
//     setState(() => _loading = false);
//   }

//   Future<void> _onStateTap(String stateId) async {
//     setState(() {
//       _loading = true;
//       selectedState = stateId;
//       selectedVillage = null;
//       selectedSubvillage = null;
//       selectedAshaUid = null;
//       villages = [];
//       subvillages = [];
//       ashaWorkers = [];
//       patients = [];
//     });
//     final sync = Provider.of<SyncService>(context, listen: false);
//     villages = await sync.fetchVillages(stateId);
//     setState(() => _loading = false);
//   }

//   Future<void> _onVillageTap(String villageId) async {
//     setState(() {
//       _loading = true;
//       selectedVillage = villageId;
//       selectedSubvillage = null;
//       selectedAshaUid = null;
//       subvillages = [];
//       ashaWorkers = [];
//       patients = [];
//     });
//     final sync = Provider.of<SyncService>(context, listen: false);
//     subvillages = await sync.fetchSubvillages(selectedState!, villageId);
//     setState(() => _loading = false);
//   }

//   Future<void> _onSubvillageTap(String subvillageId) async {
//     setState(() {
//       _loading = true;
//       selectedSubvillage = subvillageId;
//       selectedAshaUid = null;
//       ashaWorkers = [];
//       patients = [];
//     });
//     final sync = Provider.of<SyncService>(context, listen: false);
//     ashaWorkers = await sync.fetchAshaWorkers(
//       selectedState!,
//       selectedVillage!,
//       subvillageId,
//     );
//     setState(() => _loading = false);
//   }

//   Future<void> _onAshaTap(String ashaUid) async {
//     setState(() {
//       _loading = true;
//       selectedAshaUid = ashaUid;
//       patients = [];
//     });
//     final sync = Provider.of<SyncService>(context, listen: false);
//     patients = await sync.fetchPatientsForAsha(
//       selectedState!,
//       selectedVillage!,
//       selectedSubvillage!,
//       ashaUid,
//     );
//     setState(() => _loading = false);
//   }

//   Future<List<Map<String, dynamic>>> _fetchVisitsForPatient(
//     String patientId,
//   ) async {
//     final sync = Provider.of<SyncService>(context, listen: false);
//     return await sync.fetchVisitsForPatient(
//       selectedState!,
//       selectedVillage!,
//       selectedSubvillage!,
//       selectedAshaUid!,
//       patientId,
//     );
//   }

//   Widget _buildDashboardCard({
//     required String title,
//     required String subtitle,
//     required IconData icon,
//     required Color startColor,
//     required Color endColor,
//     void Function()? onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [startColor, endColor],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: const [
//             BoxShadow(
//               color: Colors.black26,
//               blurRadius: 6,
//               offset: Offset(0, 3),
//             ),
//           ],
//         ),
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           children: [
//             CircleAvatar(
//               radius: 28,
//               backgroundColor: Colors.white.withOpacity(0.3),
//               child: Icon(icon, size: 28, color: Colors.white),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     title,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     subtitle,
//                     style: const TextStyle(
//                       color: Colors.white70,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildGrid<T>({
//     required List<T> items,
//     required String Function(T) display,
//     required void Function(T) onTap,
//     required IconData icon,
//     Color startColor = Colors.tealAccent,
//     Color endColor = Colors.teal,
//     String? subtitlePrefix,
//   }) {
//     if (items.isEmpty) return const SizedBox();
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Wrap(
//         spacing: 16,
//         runSpacing: 16,
//         children: items.map((item) {
//           final subtitle = subtitlePrefix != null
//               ? '$subtitlePrefix'
//               : '${items.length} items';
//           return SizedBox(
//             width: 160,
//             child: _buildDashboardCard(
//               title: display(item),
//               subtitle: subtitle,
//               icon: icon,
//               startColor: startColor,
//               endColor: endColor,
//               onTap: () => onTap(item),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }

//   Widget _buildPatientCards() {
//     if (patients.isEmpty) return const SizedBox();
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         children: patients.map((p) {
//           final pdata = p['data'];
//           return Card(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             elevation: 4,
//             margin: const EdgeInsets.symmetric(vertical: 8),
//             child: ExpansionTile(
//               tilePadding: const EdgeInsets.symmetric(
//                 horizontal: 16,
//                 vertical: 8,
//               ),
//               leading: CircleAvatar(
//                 backgroundColor: Colors.teal.shade100,
//                 child: Icon(Icons.person, color: Colors.teal.shade900),
//               ),
//               title: Text(pdata['name'] ?? 'No Name'),
//               subtitle: Text("Age: ${pdata['age'] ?? '-'}"),
//               children: [
//                 FutureBuilder<List<Map<String, dynamic>>>(
//                   future: _fetchVisitsForPatient(pdata['id']),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting)
//                       return const Padding(
//                         padding: EdgeInsets.all(12),
//                         child: CircularProgressIndicator(),
//                       );
//                     if (snapshot.hasError)
//                       return Padding(
//                         padding: const EdgeInsets.all(12),
//                         child: Text(
//                           'Error: ${snapshot.error}',
//                           style: const TextStyle(color: Colors.red),
//                         ),
//                       );
//                     final visits = snapshot.data ?? [];
//                     if (visits.isEmpty)
//                       return const Padding(
//                         padding: EdgeInsets.all(12),
//                         child: Text(
//                           "No visits found.",
//                           style: TextStyle(fontStyle: FontStyle.italic),
//                         ),
//                       );
//                     return Column(
//                       children: visits.map((v) {
//                         final vd = v['data'];
//                         return ListTile(
//                           leading: Icon(Icons.medication, color: Colors.teal),
//                           title: Text(vd['description'] ?? 'No Description'),
//                           subtitle: Text(vd['date'] ?? 'No Date'),
//                         );
//                       }).toList(),
//                     );
//                   },
//                 ),
//               ],
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey.shade100,
//       appBar: AppBar(
//         title: const Text("Admin Dashboard"),
//         backgroundColor: Colors.teal,
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               child: Column(
//                 children: [
//                   _buildGrid<String>(
//                     items: states,
//                     display: (s) => s,
//                     onTap: _onStateTap,
//                     icon: Icons.map,
//                     subtitlePrefix: 'Select a state',
//                   ),
//                   if (selectedState != null)
//                     _buildGrid<String>(
//                       items: villages,
//                       display: (v) => v,
//                       onTap: _onVillageTap,
//                       icon: Icons.location_city,
//                       startColor: Colors.orangeAccent,
//                       endColor: Colors.deepOrange,
//                       subtitlePrefix: 'Select a village',
//                     ),
//                   if (selectedVillage != null)
//                     _buildGrid<String>(
//                       items: subvillages,
//                       display: (s) => s,
//                       onTap: _onSubvillageTap,
//                       icon: Icons.home_work,
//                       startColor: Colors.purpleAccent,
//                       endColor: Colors.deepPurple,
//                       subtitlePrefix: 'Select a subvillage',
//                     ),
//                   if (selectedSubvillage != null)
//                     _buildGrid<Map<String, dynamic>>(
//                       items: ashaWorkers,
//                       display: (a) => a['profile']?['name'] ?? 'Unknown',
//                       onTap: (a) => _onAshaTap(a['uid']),
//                       icon: Icons.person_pin_circle,
//                       startColor: Colors.blueAccent,
//                       endColor: Colors.blue,
//                       subtitlePrefix: 'Select ASHA',
//                     ),
//                   if (selectedAshaUid != null) _buildPatientCards(),
//                 ],
//               ),
//             ),
//     );
//   }
// }
