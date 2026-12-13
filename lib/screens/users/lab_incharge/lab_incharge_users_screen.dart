import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme.dart';
import '../../../routes/routes.dart';
import 'lab_incharge_screen.dart';

class LabInchargeUsersScreen extends StatefulWidget {
  const LabInchargeUsersScreen({super.key});

  @override
  State<LabInchargeUsersScreen> createState() => _LabInchargeUsersScreenState();
}

class _LabInchargeUsersScreenState extends State<LabInchargeUsersScreen> {
  // Mock data for users and their assigned incharges
  final List<Map<String, dynamic>> _userMappings = [
    {
      'username': 'admin',
      'fullName': 'System Administrator',
      'assignedIncharge': 'Hasan Ali',
      'role': 'Admin',
    },
    {
      'username': 'lab_user1',
      'fullName': 'Lab User One',
      'assignedIncharge': null,
      'role': 'Lab Technician',
    },
  ];

  final List<String> _availableIncharges = [
    'Hasan Ali',
    'Kabir Hasan',
    'Tasnim Ahmed',
  ];

  void _showMappingDialog(Map<String, dynamic> mapping) {
    String? selectedIncharge = mapping['assignedIncharge'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Set Incharge for User',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'User: ${mapping['fullName']} (${mapping['username']})',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: selectedIncharge,
                hint: const Text('Select Incharge'),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('None'),
                  ),
                  ..._availableIncharges.map(
                    (name) => DropdownMenuItem(value: name, child: Text(name)),
                  ),
                ],
                onChanged: (v) => setDialogState(() => selectedIncharge = v),
                decoration: InputDecoration(
                  labelText: 'Assigned Lab Incharge',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  mapping['assignedIncharge'] = selectedIncharge;
                });
                Navigator.pop(ctx);
              },
              child: const Text('Save Mapping'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: LabInchargeTopNav(active: AppRoutes.labInchargeUsers),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _headerSection(),
                const SizedBox(height: 20),
                _mappingTableCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Incharge User Mapping',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w800,
            fontSize: 24,
            color: AppColors.primary,
          ),
        ),
        Text(
          'Assign lab incharges to system user accounts for login access',
          style: GoogleFonts.manrope(color: Colors.grey.shade600, fontSize: 14),
        ),
      ],
    );
  }

  Widget _mappingTableCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.85),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Text(
              'User Mappings',
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(2),
              3: FixedColumnWidth(100),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                decoration: BoxDecoration(color: Colors.grey.shade50),
                children: [
                  _tableHeader('User Account'),
                  _tableHeader('Role'),
                  _tableHeader('Assigned Incharge'),
                  _tableHeader('Actions'),
                ],
              ),
              ..._userMappings.map((mapping) {
                return TableRow(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.black12)),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mapping['fullName'],
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '@${mapping['username']}',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(mapping['role']),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        mapping['assignedIncharge'] ?? 'Not Assigned',
                        style: TextStyle(
                          color: mapping['assignedIncharge'] == null
                              ? Colors.red
                              : Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showMappingDialog(mapping),
                      icon: const Icon(Icons.link, color: AppColors.primary),
                      tooltip: 'Set Incharge',
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: GoogleFonts.manrope(fontWeight: FontWeight.w800, fontSize: 13),
      ),
    );
  }
}
