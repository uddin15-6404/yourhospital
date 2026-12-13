import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';

class ConfigDepartmentScreen extends StatefulWidget {
  const ConfigDepartmentScreen({super.key});

  @override
  State<ConfigDepartmentScreen> createState() => _ConfigDepartmentScreenState();
}

class _ConfigDepartmentScreenState extends State<ConfigDepartmentScreen> {
  final _deptNameCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  final _departments = <Map<String, dynamic>>[
    {
      'name': 'ECG',
      'active': true,
      'note': 'ECG',
      'color': const Color(0xFF2F6FED),
      'icon': Icons.biotech_outlined,
    },
    {
      'name': 'ECHO Cardiogram',
      'active': true,
      'note': 'ECHO Cardiogram',
      'color': const Color(0xFF59A174),
      'icon': Icons.local_hospital_outlined,
    },
    {
      'name': 'Endoscopy/Colonoscopy',
      'active': true,
      'note': 'Endoscopy/Colonoscopy',
      'color': const Color(0xFFA159A1),
      'icon': Icons.apartment_outlined,
    },
    {
      'name': 'Histopathology / Cytology Test',
      'active': true,
      'note': 'Histopathology / Cytology Test',
      'color': const Color(0xFFE85B61),
      'icon': Icons.medication_outlined,
    },
    {
      'name': 'Microbiology (C/S)',
      'active': true,
      'note': 'Microbiology (C/S)',
      'color': const Color(0xFF59A1A1),
      'icon': Icons.science_outlined,
    },
    {
      'name': 'MRI / CT Scan',
      'active': true,
      'note': 'MRI / CT Scan',
      'color': const Color(0xFF2F6FED),
      'icon': Icons.biotech_outlined,
    },
    {
      'name': 'PATHOLOGY',
      'active': true,
      'note': 'LAB',
      'color': const Color(0xFF59A174),
      'icon': Icons.local_hospital_outlined,
    },
    {
      'name': 'ULTRASONOGRAM',
      'active': true,
      'note': 'ULTRASONOGRAM',
      'color': const Color(0xFFA159A1),
      'icon': Icons.apartment_outlined,
    },
    {
      'name': 'URINE',
      'active': true,
      'note': 'URINE',
      'color': const Color(0xFFE85B61),
      'icon': Icons.medication_outlined,
    },
    {
      'name': 'X-RAY',
      'active': true,
      'note': 'X-RAY',
      'color': const Color(0xFF59A1A1),
      'icon': Icons.science_outlined,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadDepartment(0);
  }

  @override
  void dispose() {
    _deptNameCtrl.dispose();
    _noteCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadDepartment(int index) {
    if (index < 0 || index >= _departments.length) return;
    setState(() {
      final d = _departments[index];
      _deptNameCtrl.text = d['name'];
      _noteCtrl.text = d['note'];
    });
  }

  void _showAddDeptDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _AddDeptDialog(
        onDeptCreated: (name, note, isActive) {
          setState(() {
            _departments.add({
              'name': name,
              'active': isActive,
              'note': note,
              'color': Colors.blueGrey,
              'icon': Icons.apartment_outlined,
            });
            _loadDepartment(_departments.length - 1);
          });
        },
        buildInputField: _buildInputField,
      ),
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
              Text(
                'Department Settings',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const Spacer(flex: 2),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F6FED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _showAddDeptDialog,
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Add New Department',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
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
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.apartment,
                          color: Color(0xFF2F6FED),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Departments',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: const Color(0xFF2F6FED),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildDepartmentTable(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDepartmentTable() {
    return Column(
      children: [
        // Table Header
        Container(
          color: const Color(0xFF87CEFF), // Light blue header color from image
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'NAME',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'DESCRIPTION',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(
                width: 80,
                child: Center(
                  child: Text(
                    'STATUS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 50), // For actions
            ],
          ),
        ),
        // Table Body
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _departments.length,
          separatorBuilder: (context, index) =>
              const Divider(height: 1, color: Color(0xFFEDF2F7)),
          itemBuilder: (context, index) {
            final dept = _departments[index];
            return InkWell(
              onTap: () => _showEditDeptDialog(index),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 24,
                ),
                decoration: BoxDecoration(
                  color: index % 2 == 1
                      ? const Color(0xFFF7FAFC)
                      : Colors.white,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        dept['name'].toUpperCase(),
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: const Color(0xFF1A202C),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        dept['note'],
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: const Color(0xFF4A5568),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      child: Center(
                        child: Icon(
                          dept['active']
                              ? Icons.check_circle
                              : Icons.cancel_outlined,
                          color: dept['active']
                              ? const Color(0xFF59A174)
                              : Colors.red,
                          size: 20,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 50,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.more_vert,
                          color: Color(0xFF94A3B8),
                          size: 20,
                        ),
                        onSelected: (value) {
                          if (value == 'status') {
                            setState(() {
                              _departments[index]['active'] =
                                  !_departments[index]['active'];
                            });
                          } else if (value == 'edit') {
                            _showEditDeptDialog(index);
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
                                  dept['active']
                                      ? Icons.block_outlined
                                      : Icons.check_circle_outline,
                                  size: 18,
                                  color: dept['active']
                                      ? Colors.orange.shade700
                                      : Colors.green.shade700,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  dept['active'] ? 'Inactive' : 'Active',
                                  style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: dept['active']
                                        ? Colors.orange.shade700
                                        : Colors.green.shade700,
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
              ),
            );
          },
        ),
      ],
    );
  }

  void _showEditDeptDialog(int index) {
    final dept = _departments[index];
    _deptNameCtrl.text = dept['name'];
    _noteCtrl.text = dept['note'];
    bool isActive = dept['active'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            'Edit Department',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInputField('Department Name', _deptNameCtrl),
                const SizedBox(height: 16),
                _buildInputField('Description / Notes', _noteCtrl, maxLines: 3),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Active Status',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: isActive,
                      onChanged: (val) {
                        setDialogState(() => isActive = val);
                      },
                      activeThumbColor: const Color(0xFF2F6FED),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2F6FED),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                if (_deptNameCtrl.text.isNotEmpty) {
                  setState(() {
                    _departments[index]['name'] = _deptNameCtrl.text;
                    _departments[index]['note'] = _noteCtrl.text;
                    _departments[index]['active'] = isActive;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Department updated successfully'),
                      backgroundColor: const Color(0xFF59A174),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              },
              child: Text(
                'Update',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController ctrl, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: GoogleFonts.manrope(fontWeight: FontWeight.w600, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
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
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _AddDeptDialog extends StatefulWidget {
  final Function(String name, String note, bool isActive) onDeptCreated;
  final Widget Function(
    String label,
    TextEditingController ctrl, {
    int maxLines,
  })
  buildInputField;

  const _AddDeptDialog({
    required this.onDeptCreated,
    required this.buildInputField,
  });

  @override
  State<_AddDeptDialog> createState() => _AddDeptDialogState();
}

class _AddDeptDialogState extends State<_AddDeptDialog> {
  final _nameCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _isActive = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        'Add New Department',
        style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.buildInputField('Department Name', _nameCtrl),
            const SizedBox(height: 16),
            widget.buildInputField(
              'Description / Notes',
              _noteCtrl,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Active Status',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const Spacer(),
                Switch(
                  value: _isActive,
                  onChanged: (val) => setState(() => _isActive = val),
                  activeThumbColor: const Color(0xFF2F6FED),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2F6FED),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: () {
            if (_nameCtrl.text.isNotEmpty) {
              widget.onDeptCreated(_nameCtrl.text, _noteCtrl.text, _isActive);
              Navigator.pop(context);
            }
          },
          child: Text(
            'Create',
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
