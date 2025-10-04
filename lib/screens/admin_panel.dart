import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sync_service.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  String? selectedState;
  String? selectedVillage;
  String? selectedSubvillage;
  String? selectedAshaUid;

  List<String> states = [];
  List<String> villages = [];
  List<String> subvillages = [];
  List<Map<String, dynamic>> ashaWorkers = [];
  List<Map<String, dynamic>> patients = [];

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadStates();
  }

  Future<void> _loadStates() async {
    setState(() => _loading = true);
    states = await context.read<SyncService>().fetchAllStates();
    setState(() => _loading = false);
  }

  Future<void> _onStateChanged(String? state) async {
    if (state == null) return;
    setState(() {
      selectedState = state;
      selectedVillage = null;
      selectedSubvillage = null;
      selectedAshaUid = null;
      villages = [];
      subvillages = [];
      ashaWorkers = [];
      patients = [];
      _loading = true;
    });
    villages = await context.read<SyncService>().fetchVillages(state);
    setState(() => _loading = false);
  }

  Future<void> _onVillageChanged(String? village) async {
    if (village == null) return;
    setState(() {
      selectedVillage = village;
      selectedSubvillage = null;
      selectedAshaUid = null;
      subvillages = [];
      ashaWorkers = [];
      patients = [];
      _loading = true;
    });
    subvillages = await context.read<SyncService>().fetchSubvillages(
      selectedState!,
      village,
    );
    setState(() => _loading = false);
  }

  Future<void> _onSubvillageChanged(String? subvillage) async {
    if (subvillage == null) return;
    setState(() {
      selectedSubvillage = subvillage;
      selectedAshaUid = null;
      ashaWorkers = [];
      patients = [];
      _loading = true;
    });
    ashaWorkers = await context.read<SyncService>().fetchAshaWorkers(
      selectedState!,
      selectedVillage!,
      subvillage,
    );
    setState(() => _loading = false);
  }

  Future<void> _onAshaChanged(String? ashaUid) async {
    if (ashaUid == null) return;
    setState(() {
      selectedAshaUid = ashaUid;
      patients = [];
      _loading = true;
    });
    patients = await context.read<SyncService>().fetchPatientsForAsha(
      selectedState!,
      selectedVillage!,
      selectedSubvillage!,
      ashaUid,
    );
    setState(() => _loading = false);
  }

  Future<List<Map<String, dynamic>>> _fetchVisitsForPatient(
    String patientId,
  ) async {
    return await context.read<SyncService>().fetchVisitsForPatient(
      selectedState!,
      selectedVillage!,
      selectedSubvillage!,
      selectedAshaUid!,
      patientId,
    );
  }

  // Build dropdown with icons, badges, and colorful design
  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required void Function(T?) onChanged,
    required IconData icon,
    int? badgeCount,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.teal),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          fillColor: Colors.teal.shade50,
          filled: true,
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            hint: Text('Select $label'),
            items: items
                .map(
                  (e) => DropdownMenuItem<T>(
                    value: e,
                    child: Row(
                      children: [
                        Expanded(child: Text(e.toString())),
                        if (badgeCount != null)
                          Container(
                            margin: const EdgeInsets.only(left: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.teal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badgeCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  // Build dropdown for ASHA names instead of UID
  Widget _buildAshaDropdown() {
    final items = ashaWorkers
        .map(
          (a) => {'uid': a['uid'], 'name': a['profile']?['name'] ?? 'Unknown'},
        )
        .toList();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'ASHA Worker',
          prefixIcon: const Icon(Icons.person, color: Colors.teal),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          fillColor: Colors.teal.shade50,
          filled: true,
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedAshaUid,
            isExpanded: true,
            hint: const Text('Select ASHA Worker'),
            items: items
                .map(
                  (a) => DropdownMenuItem<String>(
                    value: a['uid'],
                    child: Text(a['name']),
                  ),
                )
                .toList(),
            onChanged: _onAshaChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildPatientsList() {
    if (selectedAshaUid == null || patients.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: Text('No patients to show')),
      );
    }

    return Column(
      children: patients.map((p) {
        final data = p['data'] ?? {};
        final synced = p['synced'] ?? false;

        return Card(
          elevation: 6,
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: synced ? Colors.green : Colors.orange,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(
              data['name'] ?? 'No Name',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('Age: ${data['age'] ?? '-'}'),
            children: [
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _fetchVisitsForPatient(data['id']),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    );
                  final visits = snapshot.data!;
                  if (visits.isEmpty)
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('No visits found'),
                    );
                  return Column(
                    children: visits.map((v) {
                      final vd = v['data'] ?? {};
                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.medical_services,
                              color: Colors.redAccent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vd['description'] ?? 'No Description',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(vd['date'] ?? 'No Date'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _buildDropdown<String>(
                    label: 'State',
                    value: selectedState,
                    items: states,
                    onChanged: _onStateChanged,
                    icon: Icons.map,
                    badgeCount: states.length,
                  ),
                  if (selectedState != null)
                    _buildDropdown<String>(
                      label: 'Village',
                      value: selectedVillage,
                      items: villages,
                      onChanged: _onVillageChanged,
                      icon: Icons.apartment,
                      badgeCount: villages.length,
                    ),
                  if (selectedVillage != null)
                    _buildDropdown<String>(
                      label: 'Subvillage',
                      value: selectedSubvillage,
                      items: subvillages,
                      onChanged: _onSubvillageChanged,
                      icon: Icons.home,
                      badgeCount: subvillages.length,
                    ),
                  if (selectedSubvillage != null) _buildAshaDropdown(),
                  const SizedBox(height: 16),
                  _buildPatientsList(),
                ],
              ),
            ),
    );
  }
}
