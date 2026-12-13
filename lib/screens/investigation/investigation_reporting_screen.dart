import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';
import '../../widgets/date_input_field.dart';
import '../../widgets/invoice_search_input_field.dart';
import '../../widgets/patient_search_input_field.dart';
import '../../widgets/doctor_search_input_field.dart';
import '../../widgets/incharge_search_input_field.dart';
import '../../widgets/checked_by_search_input_field.dart';
import 'investigation_top_nav.dart';

class InvestigationReportingScreen extends StatefulWidget {
  const InvestigationReportingScreen({super.key});

  @override
  State<InvestigationReportingScreen> createState() =>
      _InvestigationReportingScreenState();
}

class _InvestigationReportingScreenState
    extends State<InvestigationReportingScreen> {
  // Controllers for left panel form
  final _dateCtrl = TextEditingController();
  final _invoiceCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _sexCtrl = TextEditingController();
  final _pidCtrl = TextEditingController();
  final _bloodGroupCtrl = TextEditingController();
  final _drCodeCtrl = TextEditingController();
  final _drNameCtrl = TextEditingController();
  final _incCodeCtrl = TextEditingController();
  final _incNameCtrl = TextEditingController();
  final _chkCodeCtrl = TextEditingController();
  final _chkNameCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  final _drCodeFocusNode = FocusNode();
  final _incCodeFocusNode = FocusNode();
  final _chkCodeFocusNode = FocusNode();
  final _commentFocusNode = FocusNode();

  String _selectedDept = 'All Departments';
  Map<String, dynamic>? _selectedInvoice;
  int _hoveredIndex = -1;

  late List<FocusNode> _resultFocusNodes;
  late List<FocusNode> _unitFocusNodes;

  @override
  void initState() {
    super.initState();

    _resultFocusNodes = List.generate(
      _testParameters.length,
      (_) => FocusNode(),
    );
    _unitFocusNodes = List.generate(_testParameters.length, (_) => FocusNode());

    // Load last invoice by default is no longer needed since we want list view first
    _dateCtrl.text = '20-May-2026';

    // Add listener to update right panel header when invoice changes
    _invoiceCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  final List<String> _departments = [
    'All Departments',
    'Pathology',
    'Hematology',
    'Biochemistry',
    'Microbiology',
    'Serology',
    'Radiology',
    'Cardiology',
  ];

  // Mock data for search
  final List<Map<String, dynamic>> _mockInvoices = [
    {
      'invoice': 'DIA-260519-009',
      'patient': 'Salina',
      'pid': 'P-260519-292',
      'date': '19-May-2026',
      'age': '20',
      'sex': 'female',
      'blood_group': 'B+',
      'department': 'Pathology',
      'test_count': 5,
      'doctor': 'Dr. Antara Labiva MBBS,BCS(Health)DMU',
    },
    {
      'invoice': 'DIA-260519-010',
      'patient': 'Ariyan Abbas',
      'pid': 'P-260101-001',
      'date': '19-May-2026',
      'age': '26',
      'sex': 'male',
      'blood_group': 'O+',
      'department': 'Radiology',
      'test_count': 3,
      'doctor': 'Dr. Kabir',
    },
    {
      'invoice': 'DIA-260519-011',
      'patient': 'Salina Aktar',
      'pid': 'P-260519-293',
      'date': '20-May-2026',
      'age': '22',
      'sex': 'female',
      'blood_group': 'A+',
      'department': 'Serology',
      'test_count': 8,
      'doctor': 'Dr. Antara Labiva MBBS,BCS(Health)DMU',
    },
  ];

  // Mock data for patient search widget
  final List<(String, String, String, String, String)> _mockPatients = [
    ('P-260519-292', 'Salina', '20', 'female', 'Dr. Antara Labiva'),
    ('P-260101-001', 'Ariyan Abbas', '26', 'male', 'Dr. Kabir'),
    ('P-251118-262', 'Abbas Uddin Samir', '34', 'male', 'Dr. Tasnim'),
  ];

  // Mock data for doctor search
  final List<(String, String, String, String, String)> _mockDoctors = [
    ('Dr. Antara Labiva', '01711111111', 'D001', 'Pathology', 'MBBS,BCS'),
    ('Dr. Kabir', '01722222222', 'D002', 'Radiology', 'MBBS,MD'),
    ('Dr. Tasnim', '01733333333', 'D003', 'Cardiology', 'MBBS,FCPS'),
  ];

  // Mock data for incharge search
  final List<(String, String, String, String, String)> _mockIncharges = [
    ('Incharge A', '01811111111', 'I001', 'Pathology', 'Manager'),
    ('Incharge B', '01822222222', 'I002', 'Radiology', 'Supervisor'),
  ];

  // Mock data for checked by search
  final List<(String, String, String, String, String)> _mockCheckedBy = [
    ('Checker X', '01911111111', 'C001', 'Lab', 'Technician'),
    ('Checker Y', '01922222222', 'C002', 'Lab', 'Specialist'),
  ];

  void _onInvoiceSelected(Map<String, dynamic> inv) {
    setState(() {
      _selectedInvoice = inv;
      _invoiceCtrl.text = inv['invoice'];
      _nameCtrl.text = inv['patient'];
      _pidCtrl.text = inv['pid'];
      _ageCtrl.text = inv['age'];
      _sexCtrl.text = inv['sex'];
      _bloodGroupCtrl.text = inv['blood_group'] ?? '';
      _drNameCtrl.text = inv['doctor'];
    });

    // Move focus to first result field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_resultFocusNodes.isNotEmpty) {
        _resultFocusNodes[0].requestFocus();
      }
    });
  }

  // Mock data for right panel table
  final List<Map<String, dynamic>> _testParameters = [
    {
      'name': 'IgG',
      'result': 'Negative(-ve)',
      'unit': 'Unit',
      'normal': 'Negative(-ve)\nNon-reactive',
    },
    {
      'name': 'IgM',
      'result': 'Negative(-ve)',
      'unit': 'Unit',
      'normal': 'Negative(-ve)',
    },
  ];

  @override
  void dispose() {
    _dateCtrl.dispose();
    _invoiceCtrl.dispose();
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _sexCtrl.dispose();
    _bloodGroupCtrl.dispose();
    _pidCtrl.dispose();
    _drCodeCtrl.dispose();
    _drNameCtrl.dispose();
    _incCodeCtrl.dispose();
    _incNameCtrl.dispose();
    _chkCodeCtrl.dispose();
    _chkNameCtrl.dispose();
    _remarksCtrl.dispose();
    for (var node in _resultFocusNodes) {
      node.dispose();
    }
    for (var node in _unitFocusNodes) {
      node.dispose();
    }
    _drCodeFocusNode.dispose();
    _incCodeFocusNode.dispose();
    _chkCodeFocusNode.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: const InvestigationTopNav(active: AppRoutes.investigation),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Panel: Lab Test Reporting Form
                  Expanded(flex: 2, child: _buildLeftFormCard()),
                  const SizedBox(width: 12),
                  // Right Panel: Test Reporting Table
                  Expanded(flex: 3, child: _buildRightReportCard()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeftFormCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          // Header
          _buildCardHeader(
            title: 'Lab Test Reporting',
            icon: Icons.settings_outlined,
            color: const Color(0xFF0D6EFD),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: Date & Department
                  _buildFormRow([
                    Expanded(
                      flex: 2,
                      child: DateInputField(
                        label: 'Date',
                        controller: _dateCtrl,
                        initialDate: DateTime.now(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildDropdownField(
                      items: _departments,
                      value: _selectedDept,
                      onChanged: (v) => setState(() => _selectedDept = v!),
                      flex: 2,
                      label: 'Department',
                    ),
                  ]),
                  const SizedBox(height: 8),
                  // Row 2: Invoice Search & Patient Search
                  _buildFormRow([
                    Expanded(
                      flex: 2,
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          textTheme: Theme.of(context).textTheme.copyWith(
                            titleMedium: GoogleFonts.manrope(
                              fontSize: 13,
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        child: InvoiceSearchInputField(
                          controller: _invoiceCtrl,
                          invoices: _mockInvoices,
                          onSelect: _onInvoiceSelected,
                          decoration: InputDecoration(
                            labelText: 'Invoice Search',
                            labelStyle: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                            isDense: true,
                            visualDensity: const VisualDensity(
                              horizontal: -0.5,
                              vertical: -0.5,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF1F4F8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.blue.shade300,
                                width: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          textTheme: Theme.of(context).textTheme.copyWith(
                            titleMedium: GoogleFonts.manrope(
                              fontSize: 13,
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        child: SearchInputField(
                          controller: _pidCtrl,
                          items: _mockPatients,
                          onSelect: (index) {
                            final p = _mockPatients[index];
                            setState(() {
                              _pidCtrl.text = p.$1;
                              _nameCtrl.text = p.$2;
                              _ageCtrl.text = p.$3;
                              _sexCtrl.text = p.$4;
                              _drNameCtrl.text = p.$5;
                            });
                          },
                          decoration: InputDecoration(
                            labelText: 'Patient Search',
                            labelStyle: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                            isDense: true,
                            visualDensity: const VisualDensity(
                              horizontal: -0.5,
                              vertical: -0.5,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF1F4F8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.blue.shade300,
                                width: 1.1,
                              ),
                            ),
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 0,
                            ),
                            suffixIcon: const Icon(
                              Icons.search,
                              size: 18,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  // Row 3: Name & Age
                  _buildFormRow([
                    _buildInputField('Name', _nameCtrl, flex: 3),
                    const SizedBox(width: 8),
                    _buildInputField('Age', _ageCtrl, flex: 1),
                  ]),
                  const SizedBox(height: 8),
                  // Row 4: Sex & Blood Group
                  _buildFormRow([
                    _buildInputField('Sex', _sexCtrl, flex: 1),
                    const SizedBox(width: 8),
                    _buildInputField('Blood Group', _bloodGroupCtrl, flex: 1),
                  ]),
                  const SizedBox(height: 12),
                  // Dr Code & Name
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 110,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            textTheme: Theme.of(context).textTheme.copyWith(
                              titleMedium: GoogleFonts.manrope(
                                fontSize: 13,
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          child: DoctorSearchInputField(
                            controller: _drCodeCtrl,
                            focusNode: _drCodeFocusNode,
                            nextFocusOnEmpty: _incCodeFocusNode,
                            doctors: _mockDoctors,
                            onSelect: (index) {
                              final d = _mockDoctors[index];
                              setState(() {
                                _drCodeCtrl.text = d.$3; // Code
                                _drNameCtrl.text = d.$1; // Name
                              });
                              _incCodeFocusNode.requestFocus();
                            },
                            decoration: InputDecoration(
                              labelText: 'Dr Code',
                              labelStyle: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                              isDense: true,
                              visualDensity: const VisualDensity(
                                horizontal: -0.5,
                                vertical: -0.5,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              suffixIcon: const SizedBox.shrink(),
                              suffixIconConstraints: const BoxConstraints(
                                minWidth: 0,
                                minHeight: 0,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF1F4F8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.blue.shade300,
                                  width: 1.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInputField('Doctor Name', _drNameCtrl),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Inc Code & Name
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 110,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            textTheme: Theme.of(context).textTheme.copyWith(
                              titleMedium: GoogleFonts.manrope(
                                fontSize: 13,
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          child: InchargeSearchInputField(
                            controller: _incCodeCtrl,
                            focusNode: _incCodeFocusNode,
                            nextFocusOnEmpty: _chkCodeFocusNode,
                            incharges: _mockIncharges,
                            onSelect: (index) {
                              final i = _mockIncharges[index];
                              setState(() {
                                _incCodeCtrl.text = i.$3; // Code
                                _incNameCtrl.text = i.$1; // Name
                              });
                              _chkCodeFocusNode.requestFocus();
                            },
                            decoration: InputDecoration(
                              labelText: 'Inc Code',
                              labelStyle: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                              isDense: true,
                              visualDensity: const VisualDensity(
                                horizontal: -0.5,
                                vertical: -0.5,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              suffixIcon: const SizedBox.shrink(),
                              suffixIconConstraints: const BoxConstraints(
                                minWidth: 0,
                                minHeight: 0,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF1F4F8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.blue.shade300,
                                  width: 1.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInputField('Incharge Name', _incNameCtrl),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Chk Code & Name
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 110,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            textTheme: Theme.of(context).textTheme.copyWith(
                              titleMedium: GoogleFonts.manrope(
                                fontSize: 13,
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          child: CheckedBySearchInputField(
                            controller: _chkCodeCtrl,
                            focusNode: _chkCodeFocusNode,
                            nextFocusOnEmpty: _commentFocusNode,
                            checkedByItems: _mockCheckedBy,
                            onSelect: (index) {
                              final c = _mockCheckedBy[index];
                              setState(() {
                                _chkCodeCtrl.text = c.$3; // Code
                                _chkNameCtrl.text = c.$1; // Name
                              });
                              _commentFocusNode.requestFocus();
                            },
                            decoration: InputDecoration(
                              labelText: 'Chk Code',
                              labelStyle: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                              isDense: true,
                              visualDensity: const VisualDensity(
                                horizontal: -0.5,
                                vertical: -0.5,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              suffixIcon: const SizedBox.shrink(),
                              suffixIconConstraints: const BoxConstraints(
                                minWidth: 0,
                                minHeight: 0,
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF1F4F8),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: Colors.blue.shade300,
                                  width: 1.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInputField(
                          'Checked By Name',
                          _chkNameCtrl,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Comment
                  Text(
                    'Comment For Report',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _remarksCtrl,
                    focusNode: _commentFocusNode,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Enter any special comment for the report...',
                      hintStyle: GoogleFonts.manrope(fontSize: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(10),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Action Buttons
                  _buildActionButtonsGrid(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightReportCard() {
    if (_selectedInvoice == null) {
      return _buildRecentInvoicesList();
    }
    return _buildReportView();
  }

  Widget _buildRecentInvoicesList() {
    final filteredInvoices = _selectedDept == 'All Departments'
        ? _mockInvoices
        : _mockInvoices
              .where((inv) => inv['department'] == _selectedDept)
              .toList();

    final borderColor = Colors.grey.shade300;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          _buildCardHeader(
            title: 'Recent Invoices',
            icon: Icons.history_outlined,
            color: const Color(0xFF0D6EFD),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Table(
                border: TableBorder.all(color: borderColor, width: 0.5),
                columnWidths: const {
                  0: FixedColumnWidth(40),
                  1: FlexColumnWidth(1.8),
                  2: FlexColumnWidth(2.5),
                  3: FlexColumnWidth(1.5),
                  4: FixedColumnWidth(60),
                },
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFF91C4FF)),
                    children: [
                      _buildTableHeader('SL'),
                      _buildTableHeader('INVOICE'),
                      _buildTableHeader('PATIENT'),
                      _buildTableHeader('DEPT.'),
                      _buildTableHeader('TESTS'),
                    ],
                  ),
                  for (int i = 0; i < filteredInvoices.length; i++) ...[
                    (() {
                      final inv = filteredInvoices[i];
                      final isHovered = _hoveredIndex == i;
                      return TableRow(
                        decoration: BoxDecoration(
                          color: isHovered ? Colors.blue.shade50 : null,
                        ),
                        children: [
                          TableCell(
                            child: InkWell(
                              onTap: () => _onInvoiceSelected(inv),
                              onHover: (hovering) {
                                setState(() {
                                  _hoveredIndex = hovering ? i : -1;
                                });
                              },
                              child: SizedBox(
                                height: 32,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (isHovered)
                                      const Icon(
                                        Icons.play_arrow,
                                        size: 14,
                                        color: Color(0xFF16A34A),
                                      ),
                                    Text(
                                      '${i + 1}',
                                      style: GoogleFonts.manrope(
                                        fontSize: 13,
                                        fontWeight: isHovered
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          TableCell(
                            child: InkWell(
                              onTap: () => _onInvoiceSelected(inv),
                              onHover: (hovering) {
                                setState(() {
                                  _hoveredIndex = hovering ? i : -1;
                                });
                              },
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  inv['invoice'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          TableCell(
                            child: InkWell(
                              onTap: () => _onInvoiceSelected(inv),
                              onHover: (hovering) {
                                setState(() {
                                  _hoveredIndex = hovering ? i : -1;
                                });
                              },
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  inv['patient'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: isHovered
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          TableCell(
                            child: InkWell(
                              onTap: () => _onInvoiceSelected(inv),
                              onHover: (hovering) {
                                setState(() {
                                  _hoveredIndex = hovering ? i : -1;
                                });
                              },
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  inv['department'] ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: isHovered
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          TableCell(
                            child: InkWell(
                              onTap: () => _onInvoiceSelected(inv),
                              onHover: (hovering) {
                                setState(() {
                                  _hoveredIndex = hovering ? i : -1;
                                });
                              },
                              child: Container(
                                height: 32,
                                alignment: Alignment.center,
                                child: Text(
                                  '${inv['test_count'] ?? 0}',
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: isHovered
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    })(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportView() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const BoxDecoration(
              color: Color(0xFF0D6EFD),
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _selectedInvoice = null),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Test Reporting',
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Invoice: ${_invoiceCtrl.text}',
                    style: GoogleFonts.manrope(
                      color: Colors.black87,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Sub-header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: const BoxDecoration(color: Color(0xFFF0F7FF)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.layers_outlined,
                  color: Color(0xFF0D6EFD),
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  'SEROLOGICAL REPORT',
                  style: GoogleFonts.montserrat(
                    color: const Color(0xFF0D6EFD),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Table
          Expanded(
            child: SingleChildScrollView(
              child: Table(
                border: TableBorder.all(
                  color: Colors.grey.shade300,
                  width: 0.5,
                ),
                columnWidths: const {
                  0: FlexColumnWidth(2),
                  1: FlexColumnWidth(2),
                  2: FlexColumnWidth(1),
                  3: FlexColumnWidth(2),
                },
                children: [
                  // Table Header
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFF91C4FF)),
                    children: [
                      _buildTableHeader('FORMAT NAME'),
                      _buildTableHeader('RESULT'),
                      _buildTableHeader('UNIT'),
                      _buildTableHeader('NORMAL VALUE'),
                    ],
                  ),
                  // Table Rows
                  for (int i = 0; i < _testParameters.length; i++) ...[
                    (() {
                      final param = _testParameters[i];
                      final isEven = i % 2 == 0;
                      return TableRow(
                        decoration: BoxDecoration(
                          color: isEven
                              ? Colors.white
                              : const Color(0xFFF1F4F8),
                        ),
                        children: [
                          TableCell(
                            verticalAlignment:
                                TableCellVerticalAlignment.middle,
                            child: _buildTableCell(param['name']),
                          ),
                          TableCell(
                            verticalAlignment: TableCellVerticalAlignment.fill,
                            child: TextField(
                              controller: TextEditingController(
                                text: param['result'],
                              ),
                              focusNode: _resultFocusNodes[i],
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) =>
                                  _unitFocusNodes[i].requestFocus(),
                              expands: true,
                              maxLines: null,
                              minLines: null,
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.left,
                              textAlignVertical: TextAlignVertical.center,
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 0,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: const OutlineInputBorder(
                                  borderRadius: BorderRadius.zero,
                                  borderSide: BorderSide(
                                    color: Colors.blue,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          TableCell(
                            verticalAlignment: TableCellVerticalAlignment.fill,
                            child: TextField(
                              controller: TextEditingController(
                                text: param['unit'],
                              ),
                              focusNode: _unitFocusNodes[i],
                              textInputAction: TextInputAction.next,
                              onSubmitted: (_) {
                                if (i < _testParameters.length - 1) {
                                  _resultFocusNodes[i + 1].requestFocus();
                                } else {
                                  _drCodeFocusNode.requestFocus();
                                }
                              },
                              expands: true,
                              maxLines: null,
                              minLines: null,
                              textAlign: TextAlign.left,
                              textAlignVertical: TextAlignVertical.center,
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 0,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: const OutlineInputBorder(
                                  borderRadius: BorderRadius.zero,
                                  borderSide: BorderSide(
                                    color: Colors.blue,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          TableCell(
                            verticalAlignment:
                                TableCellVerticalAlignment.middle,
                            child: _buildTableCell(
                              param['normal'],
                              color: const Color(0xFF16A34A),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      );
                    })(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormRow(List<Widget> children) {
    return Row(children: children);
  }

  Widget _buildInputField(
    String label,
    TextEditingController ctrl, {
    int flex = 1,
    IconData? suffixIcon,
    double vPadding = 8,
  }) {
    return Expanded(
      flex: flex,
      child: TextField(
        controller: ctrl,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          visualDensity: const VisualDensity(horizontal: -0.5, vertical: -0.5),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: vPadding,
          ),
          filled: true,
          fillColor: const Color(0xFFF1F4F8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.blue.shade300, width: 1.1),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 28,
            minHeight: 0,
          ),
          suffixIcon: suffixIcon != null
              ? Container(
                  padding: const EdgeInsets.only(right: 8, left: 4),
                  color: Colors.transparent,
                  child: Icon(suffixIcon, size: 18, color: Colors.black54),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required List<String> items,
    required String value,
    required ValueChanged<String?> onChanged,
    int flex = 1,
    String? label,
  }) {
    return Expanded(
      flex: flex,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          visualDensity: const VisualDensity(horizontal: -0.5, vertical: -0.5),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 4,
          ),
          filled: true,
          fillColor: const Color(0xFFF1F4F8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.blue.shade300, width: 1.1),
          ),
        ),
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(e, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildActionButtonsGrid() {
    return Column(
      children: [
        Row(
          children: [
            _buildActionButton(
              'Save & Continue',
              Colors.blue,
              Icons.save_outlined,
              onPressed: () {},
            ),
            const SizedBox(width: 8),
            _buildActionButton(
              'Save & Print',
              const Color(0xFF16A34A),
              Icons.print_outlined,
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildActionButton(
              'Reset',
              Colors.orange.shade700,
              Icons.refresh_outlined,
              onPressed: () {
                setState(() {
                  _invoiceCtrl.clear();
                  _nameCtrl.clear();
                  _pidCtrl.clear();
                  _ageCtrl.clear();
                  _sexCtrl.clear();
                  _bloodGroupCtrl.clear();
                  _drCodeCtrl.clear();
                  _drNameCtrl.clear();
                  _incCodeCtrl.clear();
                  _incNameCtrl.clear();
                  _chkCodeCtrl.clear();
                  _chkNameCtrl.clear();
                  _remarksCtrl.clear();
                  _selectedInvoice = null;
                });
              },
            ),
            const SizedBox(width: 8),
            _buildActionButton(
              'Exit',
              Colors.red,
              Icons.exit_to_app_outlined,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    IconData icon, {
    int flex = 1,
    VoidCallback? onPressed,
  }) {
    return Expanded(
      flex: flex,
      child: ElevatedButton.icon(
        onPressed: onPressed ?? () {},
        icon: Icon(icon, size: 16),
        label: Text(
          label,
          style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: GoogleFonts.montserrat(
          fontWeight: FontWeight.w800,
          fontSize: 12,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTableCell(
    String text, {
    Color? color,
    FontWeight? fontWeight,
    TextAlign? textAlign,
  }) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        textAlign: textAlign,
        style: GoogleFonts.manrope(
          fontSize: 13,
          color: color ?? Colors.black87,
          fontWeight: fontWeight ?? FontWeight.w500,
        ),
      ),
    );
  }
}
