import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
import '../../models/lab_test.dart';
import '../../models/lab_test_category.dart';
import '../../models/department.dart';
import '../../models/lab_collection_kit.dart';
// import '../../services/lab_test_api.dart';
// import '../../services/lab_test_category_api.dart';
// import '../../services/department_api.dart';

class ParameterForm {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController unitCtrl = TextEditingController();
  final TextEditingController normalValueCtrl = TextEditingController();
  final TextEditingController defaultResultCtrl = TextEditingController();
  bool isSectionHeader = false;

  void dispose() {
    nameCtrl.dispose();
    unitCtrl.dispose();
    normalValueCtrl.dispose();
    defaultResultCtrl.dispose();
  }
}

class ConfigLabTestScreen extends StatefulWidget {
  const ConfigLabTestScreen({super.key});

  @override
  State<ConfigLabTestScreen> createState() => _ConfigLabTestScreenState();
}

class _ConfigLabTestScreenState extends State<ConfigLabTestScreen> {
  final List<LabTest> _tests = [
    LabTest(
      id: 1,
      code: 'LAB-001',
      name: 'Complete Blood Count (CBC)',
      departmentId: 1,
      departmentName: 'Pathology',
      categoryId: 1,
      categoryName: 'Hematology',
      charge: 500,
      parameters: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    LabTest(
      id: 2,
      code: 'LAB-002',
      name: 'Blood Sugar (Fasting)',
      departmentId: 1,
      departmentName: 'Pathology',
      categoryId: 2,
      categoryName: 'Biochemistry',
      charge: 150,
      parameters: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    LabTest(
      id: 3,
      code: 'LAB-003',
      name: 'Urine Routine Examination',
      departmentId: 1,
      departmentName: 'Pathology',
      categoryId: 4,
      categoryName: 'Urine Analysis',
      charge: 200,
      parameters: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];
  final List<LabTestCategory> _categories = [
    LabTestCategory(
      id: 1,
      name: 'Hematology',
      specimenType: 'Blood',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    LabTestCategory(
      id: 2,
      name: 'Biochemistry',
      specimenType: 'Blood/Serum',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];
  final List<Department> _departments = [
    Department(
      id: 1,
      name: 'Pathology',
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];
  final List<LabCollectionKit> _collectionKits = [
    LabCollectionKit(
      id: 1,
      pcode: 'KIT-RED-01',
      name: 'Red Top Vacuum Tube',
      color: 'Red',
      charge: 50,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    LabCollectionKit(
      id: 2,
      pcode: 'KIT-BLUE-01',
      name: 'Blue Top (Sodium Citrate)',
      color: 'Blue',
      charge: 60,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    LabCollectionKit(
      id: 3,
      pcode: 'KIT-PUR-01',
      name: 'Purple Top (EDTA)',
      color: 'Purple',
      charge: 50,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  @override
  void initState() {
    super.initState();
  }

  Future<void> _createTest(Map<String, dynamic> data) async {
    setState(() {
      _tests.add(
        LabTest(
          id: _tests.length + 1,
          code: data['code'],
          name: data['name'],
          departmentId: data['department_id'],
          departmentName: _departments
              .firstWhere((d) => d.id == data['department_id'])
              .name,
          categoryId: data['category_id'],
          categoryName: data['category_id'] != null
              ? _categories.firstWhere((c) => c.id == data['category_id']).name
              : null,
          charge: data['charge'],
          parameters: [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lab test created successfully')),
      );
    }
  }

  Future<void> _updateTest(int id, Map<String, dynamic> data) async {
    setState(() {
      final index = _tests.indexWhere((t) => t.id == id);
      if (index != -1) {
        final old = _tests[index];
        _tests[index] = LabTest(
          id: old.id,
          code: data['code'] ?? old.code,
          name: data['name'] ?? old.name,
          departmentId: data['department_id'] ?? old.departmentId,
          departmentName: data['department_id'] != null
              ? _departments
                    .firstWhere((d) => d.id == data['department_id'])
                    .name
              : old.departmentName,
          categoryId: data['category_id'] ?? old.categoryId,
          categoryName: data['category_id'] != null
              ? _categories.firstWhere((c) => c.id == data['category_id']).name
              : old.categoryName,
          charge: data['charge'] ?? old.charge,
          parameters: old.parameters,
          createdAt: old.createdAt,
          updatedAt: DateTime.now(),
        );
      }
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lab test updated successfully')),
      );
    }
  }

  Future<void> _deleteTest(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lab Test'),
        content: const Text('Are you sure you want to delete this test?'),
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
        _tests.removeWhere((t) => t.id == id);
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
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
                    'Lab Test Settings',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Configure lab tests, parameters and pricing',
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
                onPressed: () => _showTestDialog(),
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Add New Test',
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
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.science_outlined,
                          color: Color(0xFF2F6FED),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Lab Tests',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: const Color(0xFF2F6FED),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildTestTable(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTestTable() {
    if (_tests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.science_outlined,
                size: 48,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'No lab tests found',
                style: GoogleFonts.manrope(
                  color: Colors.grey.shade500,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Header
        Container(
          color: const Color(0xFF87CEFF),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          child: Row(
            children: [
              SizedBox(
                width: 80,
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
                flex: 5,
                child: Text(
                  'TEST NAME [K/F]',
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
                  'DEPT (CATEGORY)',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'CHARGE',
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
                  'STAT',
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
          itemCount: _tests.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final test = _tests[index];
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 24),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      test.code,
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            test.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Kit Count
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 0,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF2F6FED,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            'K:${test.parameters.isNotEmpty ? 2 : 0}',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF2F6FED),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        // Format Count
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 0,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            'F:${test.parameters.length}',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      '${test.departmentName}${test.categoryName != null ? " (${test.categoryName})" : ""}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: const Color(0xFF4A5568),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      '${test.charge}',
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
                          color: (test.isActive)
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (test.isActive)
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
                          _showTestDialog(test: test);
                        } else if (value == 'kits') {
                          _showKitsDialog(test);
                        } else if (value == 'status') {
                          _toggleTestStatus(test);
                        } else if (value == 'delete') {
                          _deleteTest(test.id);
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
                          value: 'kits',
                          child: Row(
                            children: [
                              Icon(
                                Icons.biotech_outlined,
                                size: 18,
                                color: Colors.grey.shade700,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Set Kits',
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
                                (test.isActive)
                                    ? Icons.toggle_off_outlined
                                    : Icons.toggle_on_outlined,
                                size: 18,
                                color: (test.isActive)
                                    ? Colors.red
                                    : Colors.green,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                (test.isActive) ? 'Deactivate' : 'Activate',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: (test.isActive)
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

  void _toggleTestStatus(LabTest test) {
    setState(() {
      final index = _tests.indexWhere((t) => t.id == test.id);
      if (index != -1) {
        _tests[index] = LabTest(
          id: test.id,
          code: test.code,
          departmentId: test.departmentId,
          categoryId: test.categoryId,
          name: test.name,
          charge: test.charge,
          isActive: !test.isActive,
          createdAt: test.createdAt,
          updatedAt: DateTime.now(),
          categoryName: test.categoryName,
          departmentName: test.departmentName,
          parameters: test.parameters,
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Test ${!test.isActive ? "activated" : "deactivated"} successfully',
        ),
        backgroundColor: !test.isActive ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showKitsDialog(LabTest test) {
    List<int> selectedKitIds = test.parameters.isNotEmpty
        ? [1, 2] // Mock selected kits for demo
        : [];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Set Collection Kits',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
              ),
              Text(
                test.name,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 450,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  'Select one or more kits required for this test:',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _collectionKits.map((kit) {
                    final isSelected = selectedKitIds.contains(kit.id);
                    return InkWell(
                      onTap: () {
                        setDialogState(() {
                          if (isSelected) {
                            selectedKitIds.remove(kit.id);
                          } else {
                            selectedKitIds.add(kit.id);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF2F6FED).withValues(alpha: 0.08)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2F6FED)
                                : const Color(0xFFE2E8F0),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF2F6FED)
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF2F6FED)
                                      : const Color(0xFFCBD5E1),
                                  width: 2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              kit.name,
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? const Color(0xFF2F6FED)
                                    : const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                // Save logic here
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Collection kits updated successfully'),
                  ),
                );
              },
              child: Text(
                'Save Changes',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTestDialog({LabTest? test}) {
    final codeCtrl = TextEditingController(text: test?.code ?? '');
    final nameCtrl = TextEditingController(text: test?.name ?? '');
    final chargeCtrl = TextEditingController(
      text: test?.charge.toString() ?? '0',
    );
    int? selectedDeptId =
        test?.departmentId ??
        (_departments.isNotEmpty ? _departments[0].id : null);
    int? selectedCategoryId = test?.categoryId;
    bool isActive = test?.isActive ?? true;

    // Create parameter forms from test parameters
    List<ParameterForm> paramForms = [];
    if (test != null) {
      for (var p in test.parameters) {
        final f = ParameterForm();
        f.nameCtrl.text = p.parameterName;
        f.unitCtrl.text = p.unit;
        f.normalValueCtrl.text = p.normalValue;
        f.defaultResultCtrl.text = p.defaultResult;
        f.isSectionHeader = p.isSectionHeader;
        paramForms.add(f);
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            test == null ? 'Add New Lab Test' : 'Edit Lab Test',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 800,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildInputField('Test Name', nameCtrl)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildInputField('Test Code', codeCtrl)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownField<int>(
                          'Department',
                          selectedDeptId,
                          _departments
                              .map(
                                (d) => DropdownMenuItem(
                                  value: d.id,
                                  child: Text(d.name),
                                ),
                              )
                              .toList(),
                          (v) => setDialogState(() => selectedDeptId = v),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDropdownField<int?>(
                          'Category',
                          selectedCategoryId,
                          [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('None'),
                            ),
                            ..._categories.map(
                              (c) => DropdownMenuItem<int?>(
                                value: c.id,
                                child: Text(c.name),
                              ),
                            ),
                          ],
                          (v) => setDialogState(() => selectedCategoryId = v),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildInputField(
                          'Charge (BDT)',
                          chargeCtrl,
                          isNumeric: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Active Status Toggle
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status',
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: const Color(0xFF475569),
                            ),
                          ),
                          Switch(
                            value: isActive,
                            onChanged: (v) =>
                                setDialogState(() => isActive = v),
                            activeThumbColor: const Color(0xFF2F6FED),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Format Section
                  Row(
                    children: [
                      const Icon(
                        Icons.list_alt_outlined,
                        size: 20,
                        color: Color(0xFF2F6FED),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Format',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => setDialogState(
                          () => paramForms.add(ParameterForm()),
                        ),
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text('Add Format'),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),

                  ReorderableListView.builder(
                    buildDefaultDragHandles: false,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: paramForms.length,
                    onReorder: (oldIndex, newIndex) {
                      setDialogState(() {
                        if (newIndex > oldIndex) newIndex -= 1;
                        final item = paramForms.removeAt(oldIndex);
                        paramForms.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final f = paramForms[index];
                      return Container(
                        key: ValueKey(f),
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                // Serial Number and Drag Handle
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF2F6FED,
                                    ).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '#${index + 1}',
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                      color: const Color(0xFF2F6FED),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildInputField(
                                    'Format Name',
                                    f.nameCtrl,
                                  ),
                                ),
                                const SizedBox(width: 24),
                                Row(
                                  children: [
                                    Checkbox(
                                      value: f.isSectionHeader,
                                      onChanged: (v) => setDialogState(
                                        () => f.isSectionHeader = v ?? false,
                                      ),
                                    ),
                                    const Text(
                                      'Header',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  onPressed: () => setDialogState(
                                    () => paramForms.removeAt(index),
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                ),
                                ReorderableDragStartListener(
                                  index: index,
                                  child: const Icon(
                                    Icons.drag_indicator,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                            if (!f.isSectionHeader) ...[
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Column(
                                      children: [
                                        _buildInputField('Unit', f.unitCtrl),
                                        const SizedBox(height: 12),
                                        _buildInputField(
                                          'Default Result',
                                          f.defaultResultCtrl,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 3,
                                    child: _buildInputField(
                                      'Normal Value',
                                      f.normalValueCtrl,
                                      minLines: 3,
                                      maxLines: 8,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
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
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                if (nameCtrl.text.isNotEmpty &&
                    codeCtrl.text.isNotEmpty &&
                    selectedDeptId != null) {
                  final data = {
                    'code': codeCtrl.text,
                    'name': nameCtrl.text,
                    'department_id': selectedDeptId,
                    'category_id': selectedCategoryId,
                    'charge': int.tryParse(chargeCtrl.text) ?? 0,
                    // Parameters would be mapped here for a real save
                  };
                  if (test == null) {
                    _createTest(data);
                  } else {
                    _updateTest(test.id, data);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(
                test == null ? 'Create' : 'Update',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller, {
    bool isNumeric = false,
    int? maxLines = 1,
    int? minLines,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: minLines,
      keyboardType: isNumeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : (maxLines == null || maxLines > 1
                ? TextInputType.multiline
                : TextInputType.text),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.manrope(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: const Color(0xFF64748B),
        ),
        floatingLabelStyle: GoogleFonts.manrope(
          fontWeight: FontWeight.w800,
          fontSize: 14,
          color: const Color(0xFF2F6FED),
        ),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2F6FED), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      style: const TextStyle(
        fontSize: 13,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildDropdownField<T>(
    String label,
    T? value,
    List<DropdownMenuItem<T>> items,
    Function(T?) onChanged,
  ) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.manrope(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: const Color(0xFF64748B),
        ),
        floatingLabelStyle: GoogleFonts.manrope(
          fontWeight: FontWeight.w800,
          fontSize: 14,
          color: const Color(0xFF2F6FED),
        ),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2F6FED), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      style: const TextStyle(
        fontSize: 13,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
