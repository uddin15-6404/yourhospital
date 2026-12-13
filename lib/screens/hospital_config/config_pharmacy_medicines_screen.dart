import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';

class ConfigPharmacyMedicinesScreen extends StatefulWidget {
  const ConfigPharmacyMedicinesScreen({super.key});

  @override
  State<ConfigPharmacyMedicinesScreen> createState() =>
      _ConfigPharmacyMedicinesScreenState();
}

class _ConfigPharmacyMedicinesScreenState
    extends State<ConfigPharmacyMedicinesScreen> {
  final List<String> _medicineGroups = [
    'Antibiotics',
    'Analgesics',
    'Vitamins',
    'PPI',
    'Others',
  ];

  final List<Map<String, dynamic>> _medicines = [
    {
      'id': 1,
      'name': 'Paracetamol',
      'code': 'MED-001',
      'group': 'Analgesics',
      'type': 'Tablet',
      'strength': '500mg',
      'purchase': 2.5,
      'sale': 4.0,
      'active': true,
    },
    {
      'id': 2,
      'name': 'Ceftriaxone',
      'code': 'MED-144',
      'group': 'Antibiotics',
      'type': 'Injection',
      'strength': '1g',
      'purchase': 12.0,
      'sale': 16.0,
      'active': true,
    },
    {
      'id': 3,
      'name': 'Omeprazole',
      'code': 'MED-220',
      'group': 'PPI',
      'type': 'Capsule',
      'strength': '20mg',
      'purchase': 3.0,
      'sale': 5.0,
      'active': true,
    },
  ];

  void _toggleMedicineStatus(Map<String, dynamic> medicine) {
    setState(() {
      medicine['active'] = !medicine['active'];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Medicine status updated successfully'),
        backgroundColor: medicine['active'] ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _deleteMedicine(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Medicine'),
        content: const Text('Are you sure you want to delete this medicine?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _medicines.removeWhere((s) => s['id'] == id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medicine deleted successfully')),
        );
      }
    }
  }

  void _showMedicineDialog({Map<String, dynamic>? medicine}) {
    final nameCtrl = TextEditingController(text: medicine?['name'] ?? '');
    final codeCtrl = TextEditingController(text: medicine?['code'] ?? '');
    final typeCtrl = TextEditingController(text: medicine?['type'] ?? '');
    final strengthCtrl = TextEditingController(
      text: medicine?['strength'] ?? '',
    );
    final purchaseCtrl = TextEditingController(
      text: medicine?['purchase']?.toString() ?? '',
    );
    final saleCtrl = TextEditingController(
      text: medicine?['sale']?.toString() ?? '',
    );
    String? selectedGroup = medicine?['group'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            medicine == null ? 'Add New Medicine' : 'Edit Medicine',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputField('Medicine Name', nameCtrl),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildInputField('Code', codeCtrl)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDropdownField(
                          'Group',
                          selectedGroup,
                          _medicineGroups,
                          (val) => setDialogState(() => selectedGroup = val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildInputField('Type', typeCtrl)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInputField('Strength', strengthCtrl),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInputField('Purchase Price', purchaseCtrl),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: _buildInputField('Sale Price', saleCtrl)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancel',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2F6FED),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (nameCtrl.text.isEmpty ||
                    codeCtrl.text.isEmpty ||
                    selectedGroup == null) {
                  return;
                }

                setState(() {
                  if (medicine == null) {
                    _medicines.add({
                      'id': DateTime.now().millisecondsSinceEpoch,
                      'name': nameCtrl.text,
                      'code': codeCtrl.text,
                      'group': selectedGroup,
                      'type': typeCtrl.text,
                      'strength': strengthCtrl.text,
                      'purchase': double.tryParse(purchaseCtrl.text) ?? 0.0,
                      'sale': double.tryParse(saleCtrl.text) ?? 0.0,
                      'active': true,
                    });
                  } else {
                    medicine['name'] = nameCtrl.text;
                    medicine['code'] = codeCtrl.text;
                    medicine['group'] = selectedGroup;
                    medicine['type'] = typeCtrl.text;
                    medicine['strength'] = strengthCtrl.text;
                    medicine['purchase'] =
                        double.tryParse(purchaseCtrl.text) ?? 0.0;
                    medicine['sale'] = double.tryParse(saleCtrl.text) ?? 0.0;
                  }
                });
                Navigator.pop(ctx);
              },
              child: Text(
                medicine == null ? 'Add Medicine' : 'Save Changes',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF2F6FED),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    List<String> items,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              hint: Text(
                'Select',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  color: const Color(0xFF94A3B8),
                ),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF64748B),
              ),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(
                  context,
                ).pushReplacementNamed(AppRoutes.config),
                icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                label: Text(
                  'Back',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Pharmacy Medicine Settings',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Configure medicines, pricing and categories',
                    style: GoogleFonts.manrope(
                      color: const Color(0xFF64748B),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 2),
              ElevatedButton.icon(
                onPressed: () => _showMedicineDialog(),
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Add New Medicine',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F6FED),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_buildMedicineTable()],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMedicineTable() {
    return Column(
      children: [
        // Header
        Container(
          color: const Color(0xFF87CEFF),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(
                  'CODE',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  'MEDICINE NAME',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'GROUP',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'PRICE (P/S)',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(
                width: 50,
                child: Text(
                  'STATUS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 50),
            ],
          ),
        ),
        // Rows
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _medicines.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final medicine = _medicines[index];
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 24),
              child: Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: Text(
                      medicine['code'],
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine['name'],
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          '${medicine['type']} | ${medicine['strength']}',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      medicine['group'],
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: const Color(0xFF4A5568),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${medicine['purchase']} / ${medicine['sale']}',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                        color: const Color(0xFF2F6FED),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    child: Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: (medicine['active'])
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (medicine['active'])
                                  ? const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.3)
                                  : const Color(
                                      0xFFEF4444,
                                    ).withValues(alpha: 0.3),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    child: PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert,
                        size: 16,
                        color: Color(0xFF64748B),
                      ),
                      padding: EdgeInsets.zero,
                      onSelected: (value) {
                        if (value == 'edit') {
                          _showMedicineDialog(medicine: medicine);
                        } else if (value == 'status') {
                          _toggleMedicineStatus(medicine);
                        } else if (value == 'delete') {
                          _deleteMedicine(medicine['id']);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: Colors.grey.shade700,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Edit',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'status',
                          child: Row(
                            children: [
                              Icon(
                                (medicine['active'])
                                    ? Icons.toggle_off_outlined
                                    : Icons.toggle_on_outlined,
                                size: 18,
                                color: (medicine['active'])
                                    ? Colors.red
                                    : Colors.green,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                (medicine['active'])
                                    ? 'Deactivate'
                                    : 'Activate',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: (medicine['active'])
                                      ? Colors.red
                                      : Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Delete',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
