import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

import '../../routes/routes.dart';
import '../../widgets/due_invoice_search_input_field.dart';
import '../../widgets/patient_search_input_field.dart';
import 'diagnostics_top_nav.dart';

class DiagnosticsInvoiceReturnScreen extends StatefulWidget {
  const DiagnosticsInvoiceReturnScreen({super.key});

  @override
  State<DiagnosticsInvoiceReturnScreen> createState() =>
      _DiagnosticsInvoiceReturnScreenState();
}

class _DiagnosticsInvoiceReturnScreenState
    extends State<DiagnosticsInvoiceReturnScreen> {
  static const double _summaryLabelWidth = 96;
  static const double _summaryValueWidth = 96;

  final _invoiceSearchCtrl = TextEditingController();
  final _patientSearchCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _sexCtrl = TextEditingController();
  final _bloodGroupCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _createDateCtrl = TextEditingController();
  final _deliveryDateCtrl = TextEditingController();
  final _collectCtrl = TextEditingController(text: '0');
  final _comCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _patientSearchNode = FocusNode();
  final _invoiceSearchNode = FocusNode();
  final _collectNode = FocusNode();
  final _comNode = FocusNode();
  final _savePrintNode = FocusNode();
  final _saveContinueNode = FocusNode();
  final _exitNode = FocusNode();
  int? _hoveredSummaryActionIndex;

  int? _selectedInvoiceId;
  final Map<int, Set<int>> _selectedReturnRowsByInvoice = {};

  final _patients = const [
    (
      'Ariyan Abbas',
      '017421842985',
      'P-260101-001',
      'Balco Trade Center',
      'Jan 01, 2026',
    ),
    (
      'Abbas Uddin Samir',
      '01742145845',
      'P-251118-262',
      'Balco Trade Center',
      'Nov 18, 2025',
    ),
    ('Khushi', 'N/A', 'P-251115-261', 'N/A', 'Nov 15, 2025'),
    ('Rubina', 'N/A', 'P-251115-260', 'N/A', 'Nov 15, 2025'),
  ];

  final Map<String, String> _patientBloodGroups = const {
    'P-260101-001': 'B+',
    'P-251118-262': 'A+',
    'P-251115-261': 'O+',
    'P-251115-260': 'AB+',
  };

  final _dueInvoices = List.generate(
    7,
    (i) => {
      'id': i + 1,
      'invoiceNo': 'DGN-2604${i + 10}',
      'date': '24-Apr-2026',
      'total': 1800 + i * 110,
      'paid': 700 + i * 90,
      'due': 1100 + i * 20,
    },
  );

  final Map<int, List<Map<String, dynamic>>> _invoiceTestsById = {
    1: [
      {
        'serial': 'LT-100',
        'service': 'CBC',
        'charge': 600,
        'lessPct': 5,
        'less': 30,
        'price': 570,
      },
      {
        'serial': 'LT-101',
        'service': 'Blood Sugar',
        'charge': 500,
        'lessPct': 4,
        'less': 20,
        'price': 480,
      },
      {
        'serial': 'LT-102',
        'service': 'Serum Creatinine',
        'charge': 700,
        'lessPct': 0,
        'less': 0,
        'price': 700,
      },
      {
        'serial': 'LT-103',
        'service': 'Urine R/E',
        'charge': 450,
        'lessPct': 0,
        'less': 0,
        'price': 450,
      },
      {
        'serial': 'LT-104',
        'service': 'Lipid Profile',
        'charge': 1200,
        'lessPct': 10,
        'less': 120,
        'price': 1080,
      },
    ],
    2: [
      {
        'serial': 'LT-105',
        'service': 'TSH',
        'charge': 850,
        'lessPct': 5,
        'less': 42,
        'price': 808,
      },
      {
        'serial': 'LT-106',
        'service': 'Free T4',
        'charge': 950,
        'lessPct': 10,
        'less': 95,
        'price': 855,
      },
      {
        'serial': 'LT-107',
        'service': 'ESR',
        'charge': 300,
        'lessPct': 0,
        'less': 0,
        'price': 300,
      },
    ],
    3: [
      {
        'serial': 'LT-108',
        'service': 'SGPT',
        'charge': 550,
        'lessPct': 5,
        'less': 28,
        'price': 522,
      },
      {
        'serial': 'LT-109',
        'service': 'SGOT',
        'charge': 550,
        'lessPct': 5,
        'less': 28,
        'price': 522,
      },
      {
        'serial': 'LT-110',
        'service': 'LFT',
        'charge': 1200,
        'lessPct': 8,
        'less': 96,
        'price': 1104,
      },
    ],
    4: [
      {
        'serial': 'LT-111',
        'service': 'CRP',
        'charge': 900,
        'lessPct': 10,
        'less': 90,
        'price': 810,
      },
    ],
    5: [
      {
        'serial': 'LT-112',
        'service': 'Dengue NS1',
        'charge': 1100,
        'lessPct': 5,
        'less': 55,
        'price': 1045,
      },
    ],
    6: [
      {
        'serial': 'LT-113',
        'service': 'Typhoid IgM',
        'charge': 950,
        'lessPct': 6,
        'less': 57,
        'price': 893,
      },
    ],
    7: [
      {
        'serial': 'LT-114',
        'service': 'Vitamin D',
        'charge': 1400,
        'lessPct': 10,
        'less': 140,
        'price': 1260,
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _savePrintNode.addListener(_onSummaryActionFocusChanged);
    _saveContinueNode.addListener(_onSummaryActionFocusChanged);
    _exitNode.addListener(_onSummaryActionFocusChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _patientSearchNode.requestFocus();
    });
  }

  void _onSummaryActionFocusChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _invoiceSearchCtrl.dispose();
    _patientSearchCtrl.dispose();
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _sexCtrl.dispose();
    _bloodGroupCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _createDateCtrl.dispose();
    _deliveryDateCtrl.dispose();
    _collectCtrl.dispose();
    _comCtrl.dispose();
    _remarksCtrl.dispose();
    _patientSearchNode.dispose();
    _invoiceSearchNode.dispose();
    _collectNode.dispose();
    _comNode.dispose();
    _savePrintNode.removeListener(_onSummaryActionFocusChanged);
    _saveContinueNode.removeListener(_onSummaryActionFocusChanged);
    _exitNode.removeListener(_onSummaryActionFocusChanged);
    _savePrintNode.dispose();
    _saveContinueNode.dispose();
    _exitNode.dispose();
    super.dispose();
  }

  InputDecoration _decoration(
    String label, {
    Widget? suffix,
    bool compact = false,
  }) => InputDecoration(
    labelText: label,
    floatingLabelBehavior: FloatingLabelBehavior.auto,
    labelStyle: TextStyle(
      color: Colors.blue.shade600,
      fontSize: compact ? 11 : 12,
      fontWeight: FontWeight.w700,
    ),
    isDense: true,
    visualDensity: const VisualDensity(horizontal: -0.5, vertical: -0.5),
    filled: true,
    fillColor: const Color(0xFFF1F4F8),
    contentPadding: EdgeInsets.symmetric(
      horizontal: 14,
      vertical: compact ? 6 : 8,
    ),
    constraints: compact ? const BoxConstraints.tightFor(height: 30) : null,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: const Color(0xFF9BB9E4).withValues(alpha: 0.9),
        width: 1.1,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: const Color(0xFF9BB9E4).withValues(alpha: 0.9),
        width: 1.1,
      ),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: Color(0xFF2F6FED), width: 1.3),
    ),
    suffixIcon: suffix,
    suffixIconConstraints: compact
        ? const BoxConstraints(minWidth: 32, minHeight: 32)
        : null,
  );

  Widget _sectionCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: child,
      ),
    );
  }

  Map<String, dynamic> get _selectedInvoice {
    return _dueInvoices.firstWhere(
      (e) => e['id'] == _selectedInvoiceId,
      orElse: () => {
        'id': 0,
        'invoiceNo': '-',
        'date': '-',
        'total': 0,
        'paid': 0,
        'due': 0,
      },
    );
  }

  List<Map<String, dynamic>> get _dueInvoicesLatestFirst =>
      _dueInvoices.reversed.toList(growable: false);

  List<(String, String, String, String, String)> get _dueInvoiceSearchItems {
    return _dueInvoicesLatestFirst
        .map(
          (inv) => (
            inv['invoiceNo'].toString(),
            inv['date'].toString(),
            _money(inv['total'] as num),
            _money(inv['paid'] as num),
            _money(inv['due'] as num),
          ),
        )
        .toList();
  }

  void _selectPatient(int index) {
    final p = _patients[index];
    setState(() {
      _patientSearchCtrl.text = p.$3;
      _nameCtrl.text = p.$1;
      _contactCtrl.text = p.$2 == 'N/A' ? '' : p.$2;
      _addressCtrl.text = p.$4 == 'N/A' ? '' : p.$4;
      _bloodGroupCtrl.text = _patientBloodGroups[p.$3] ?? '';
      _createDateCtrl.clear();
      _deliveryDateCtrl.clear();
      _ageCtrl.text = '30Y 0M 0D';
      _sexCtrl.text = 'Male';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_invoiceSearchNode.canRequestFocus) return;
      _invoiceSearchNode.requestFocus();
    });
  }

  void _applyInvoiceToForm(Map<String, dynamic> invoice) {
    setState(() {
      final invoiceId = invoice['id'] as int;
      _selectedInvoiceId = invoiceId;
      final invoiceDate = invoice['date'].toString();
      _invoiceSearchCtrl.text = invoice['invoiceNo'].toString();
      _createDateCtrl.text = invoiceDate;
      _deliveryDateCtrl.text = invoiceDate;
      _selectedReturnRowsByInvoice[invoiceId] = <int>{};
      _collectCtrl.text = '0';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_collectNode.canRequestFocus) return;
      _collectNode.requestFocus();
    });
  }

  void _selectDueInvoiceSearch(int index) {
    if (index < 0 || index >= _dueInvoicesLatestFirst.length) return;
    _applyInvoiceToForm(_dueInvoicesLatestFirst[index]);
  }

  String _money(num value) => value.toStringAsFixed(0);

  List<Map<String, dynamic>> get _selectedInvoiceTests {
    final id = _selectedInvoiceId;
    if (id == null) return const [];
    return _invoiceTestsById[id] ?? const [];
  }

  Set<int> get _selectedReturnRows {
    final id = _selectedInvoiceId;
    if (id == null) return <int>{};
    return _selectedReturnRowsByInvoice[id] ?? <int>{};
  }

  bool _isTestSelected(int index) => _selectedReturnRows.contains(index);

  void _toggleTestSelection(int index, bool selected) {
    final id = _selectedInvoiceId;
    if (id == null) return;
    final rows = Set<int>.from(_selectedReturnRowsByInvoice[id] ?? <int>{});
    setState(() {
      if (selected) {
        rows.add(index);
      } else {
        rows.remove(index);
      }
      _selectedReturnRowsByInvoice[id] = rows;
      _collectCtrl.text = _money(_calculatedRefundAmount());
    });
  }

  double _calculatedRefundAmount() {
    final tests = _selectedInvoiceTests;
    if (tests.isEmpty || _selectedReturnRows.isEmpty) return 0.0;

    final lessApply = tests.fold<double>(
      0,
      (sum, t) => sum + ((t['less'] as num?)?.toDouble() ?? 0.0),
    );

    final selectedAfterItemLess = tests.asMap().entries.fold<double>(0, (sum, e) {
      if (!_selectedReturnRows.contains(e.key)) return sum;
      final t = e.value;
      final charge = (t['charge'] as num?)?.toDouble() ?? 0.0;
      final less = (t['less'] as num?)?.toDouble() ?? 0.0;
      final itemNet = charge - less;
      return sum + (itemNet < 0 ? 0.0 : itemNet);
    });

    final afterBothLess = selectedAfterItemLess - lessApply;
    return afterBothLess > 0 ? afterBothLess : 0.0;
  }

  Widget _patientSection() {
    final selected = _selectedInvoice;
    final total = (selected['total'] as num).toDouble();
    final paid = (selected['paid'] as num).toDouble();
    final lessApply = _selectedInvoiceTests.fold<double>(
      0,
      (sum, t) => sum + ((t['less'] as num?)?.toDouble() ?? 0.0),
    );
    final payable = (total - lessApply) > 0 ? (total - lessApply) : 0.0;
    final due = (total - paid) > 0 ? (total - paid) : 0.0;
    final returnInput = _calculatedRefundAmount();
    final safeReturn = returnInput < 0
        ? 0.0
        : (returnInput > total ? total : returnInput);

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Diagnostics Invoice Return',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F6DDC),
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: PatientSearchInputField(
                  controller: _patientSearchCtrl,
                  focusNode: _patientSearchNode,
                  autofocus: true,
                  decoration: _decoration(
                    'Patient Search',
                    compact: true,
                    suffix: const Icon(Icons.search, size: 20),
                  ),
                  patients: _patients,
                  onSelect: _selectPatient,
                  nextFocusOnEmpty: _invoiceSearchNode,
                  onNonEmptySubmit: () {
                    if (_patientSearchCtrl.text.trim().isEmpty) return;
                    if (!_invoiceSearchNode.canRequestFocus) return;
                    _invoiceSearchNode.requestFocus();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DueInvoiceSearchInputField(
                  controller: _invoiceSearchCtrl,
                  focusNode: _invoiceSearchNode,
                  invoices: _dueInvoiceSearchItems,
                  onSelect: _selectDueInvoiceSearch,
                  decoration: _decoration(
                    'Invoice Search',
                    compact: true,
                    suffix: const Icon(Icons.search, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 155,
                child: TextField(
                  controller: _createDateCtrl,
                  readOnly: true,
                  decoration: _decoration('Create Date', compact: true),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 155,
                child: TextField(
                  controller: _deliveryDateCtrl,
                  readOnly: true,
                  decoration: _decoration('Delivery Date', compact: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _nameCtrl,
                  readOnly: true,
                  decoration: _decoration('Patient Name'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 145,
                child: TextField(
                  controller: _ageCtrl,
                  readOnly: true,
                  decoration: _decoration('Age'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _sexCtrl,
                  readOnly: true,
                  decoration: _decoration('Sex'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 130,
                child: TextField(
                  controller: _bloodGroupCtrl,
                  readOnly: true,
                  decoration: _decoration('Blood Group'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 180,
                child: TextField(
                  controller: _contactCtrl,
                  readOnly: true,
                  decoration: _decoration('Contact'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _addressCtrl,
                  readOnly: true,
                  maxLines: 1,
                  decoration: _decoration('Address'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _invoiceStyleTestTable()),
              const SizedBox(width: 8),
              SizedBox(
                width: 220,
                child: _invoiceStyleSummary(
                  total: total,
                  lessApply: lessApply,
                  payable: payable,
                  paid: paid,
                  due: due,
                  totalReturn: safeReturn,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _invoiceStyleTestTable() {
    const tableViewportHeight = 340.0;
    final tests = _selectedInvoiceTests;
    final blankRows = math.max(0, 12 - tests.length);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF5F6368)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: tableViewportHeight,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Container(
                  color: const Color.fromARGB(255, 0, 222, 103),
                  child: Table(
                    border: TableBorder(
                      horizontalInside: BorderSide(color: Color(0xFF5F6368)),
                      verticalInside: BorderSide(color: Color(0xFF5F6368)),
                    ),
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    columnWidths: {
                      0: FlexColumnWidth(1.2),
                      1: FlexColumnWidth(4.9),
                      2: FlexColumnWidth(1.4),
                      3: FlexColumnWidth(1.0),
                      4: FlexColumnWidth(1.2),
                      5: FlexColumnWidth(1.4),
                      6: FlexColumnWidth(0.6),
                    },
                    children: [
                      TableRow(
                        children: [
                          _ServiceHeaderCell('Ser. ID'),
                          _ServiceHeaderCell('Service Name'),
                          _ServiceHeaderCell('Charge', textAlign: TextAlign.right),
                          _ServiceHeaderCell('Less %', textAlign: TextAlign.right),
                          _ServiceHeaderCell('Less', textAlign: TextAlign.right),
                          _ServiceHeaderCell('Price', textAlign: TextAlign.right),
                          _ServiceHeaderCell('Mark', textAlign: TextAlign.center),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ScrollbarTheme(
                data: ScrollbarTheme.of(context).copyWith(
                  thumbVisibility: const WidgetStatePropertyAll(true),
                  trackVisibility: const WidgetStatePropertyAll(true),
                  thickness: const WidgetStatePropertyAll(10),
                  radius: const Radius.circular(10),
                  thumbColor: const WidgetStatePropertyAll(Color(0xFF7FA4E8)),
                  trackColor: const WidgetStatePropertyAll(Color(0xFFEAF1FF)),
                  trackBorderColor: const WidgetStatePropertyAll(
                    Color(0xFFBFD1F3),
                  ),
                ),
                child: Scrollbar(
                  thumbVisibility: true,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Table(
                        border: const TableBorder(
                          horizontalInside: BorderSide(color: Color(0xFF5F6368)),
                          verticalInside: BorderSide(color: Color(0xFF5F6368)),
                        ),
                        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                        columnWidths: const {
                          0: FlexColumnWidth(1.2),
                          1: FlexColumnWidth(4.9),
                          2: FlexColumnWidth(1.4),
                          3: FlexColumnWidth(1.0),
                          4: FlexColumnWidth(1.2),
                          5: FlexColumnWidth(1.4),
                          6: FlexColumnWidth(0.6),
                        },
                        children: [
                          ...tests.asMap().entries.map((entry) {
                            final i = entry.key;
                            final t = entry.value;
                            return TableRow(
                              children: [
                                _ServiceDataCell(t['serial'].toString()),
                                _ServiceDataCell(
                                  t['service'].toString(),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                                _ServiceDataCell(
                                  _money(t['charge'] as num),
                                  textAlign: TextAlign.right,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                                _ServiceDataCell(
                                  _money(t['lessPct'] as num),
                                  textAlign: TextAlign.right,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                                _ServiceDataCell(
                                  _money(t['less'] as num),
                                  textAlign: TextAlign.right,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                                _ServiceDataCell(
                                  _money(t['price'] as num),
                                  textAlign: TextAlign.right,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                                _ServiceSelectCell(
                                  value: _isTestSelected(i),
                                  onChanged: (checked) =>
                                      _toggleTestSelection(i, checked),
                                ),
                              ],
                            );
                          }),
                          ...List.generate(
                            blankRows,
                            (_) => const TableRow(
                              children: [
                                _ServiceDataCell(''),
                                _ServiceDataCell(''),
                                _ServiceDataCell(''),
                                _ServiceDataCell(''),
                                _ServiceDataCell(''),
                                _ServiceDataCell(''),
                                _ServiceDataCell(''),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _invoiceStyleSummary({
    required double total,
    required double lessApply,
    required double payable,
    required double paid,
    required double due,
    required double totalReturn,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF5F6368)),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          _summaryTotalAmountBox(
            _money(total),
            boxBgColor: const Color(0xFFE3F2FD),
          ),
          const SizedBox(height: 6),
          _summaryValueRow(
            'Less Apply',
            _money(lessApply),
            boxBgColor: const Color(0xFFF1E8FF),
          ),
          const SizedBox(height: 6),
          _summaryValueRow(
            'Payable',
            _money(payable),
            boxBgColor: const Color(0xFFE0F7F4),
          ),
          const SizedBox(height: 6),
          _summaryValueRow(
            'Paid',
            _money(paid),
            boxBgColor: const Color(0xFFDFF5E6),
          ),
          const SizedBox(height: 6),
          _summaryValueRow(
            'Due',
            _money(due < 0 ? 0 : due),
            bold: true,
            labelColor: Colors.red,
            valueColor: Colors.red,
            boxBgColor: const Color(0xFFFFE3E3),
          ),
          const SizedBox(height: 6),
          _summaryValueRow(
            'Refunded',
            _money(totalReturn),
            boxBgColor: const Color(0xFFFFE8CC),
          ),
          const SizedBox(height: 6),
          _summaryInputRow(
            'Refund',
            _collectCtrl,
            boxBgColor: const Color(0xFFFFE8CC),
            focusNode: _collectNode,
            nextFocusNode: _comNode,
            readOnly: false,
          ),
          const SizedBox(height: 6),
          _summaryInputRow(
            'Comm',
            _comCtrl,
            boxBgColor: const Color(0xFFF1F3F5),
            numeric: false,
            focusNode: _comNode,
            nextFocusNode: _savePrintNode,
          ),
          const SizedBox(height: 10),
          _summaryActionButtons(),
        ],
      ),
    );
  }

  Widget _summaryActionButtons() {
    final focusedIndex = _savePrintNode.hasFocus
        ? 0
        : _saveContinueNode.hasFocus
        ? 1
        : _exitNode.hasFocus
        ? 2
        : null;
    final activeIndex = _hoveredSummaryActionIndex ?? focusedIndex;
    final isSavePrintActive = activeIndex == 0;
    final isSaveContinueActive = activeIndex == 1;
    final isExitActive = activeIndex == 2;
    final hasAnyActive = activeIndex != null;
    final savePrintScale = !hasAnyActive || isSavePrintActive ? 1.0 : 0.92;
    final saveContinueScale = !hasAnyActive || isSaveContinueActive
        ? 1.0
        : 0.92;
    final exitScale = !hasAnyActive || isExitActive ? 1.0 : 0.92;

    return Column(
      children: [
        AnimatedScale(
          scale: savePrintScale,
          duration: const Duration(milliseconds: 120),
          child: SizedBox(
            width: double.infinity,
            child: MouseRegion(
              onEnter: (_) => setState(() => _hoveredSummaryActionIndex = 0),
              onExit: (_) {
                if (_hoveredSummaryActionIndex == 0) {
                  setState(() => _hoveredSummaryActionIndex = null);
                }
              },
              child: Focus(
                onKeyEvent: (_, event) => _onSummaryActionKey(
                  event,
                  currentNode: _savePrintNode,
                  onEnter: _onSaveAndPrint,
                ),
                child: ElevatedButton.icon(
                  focusNode: _savePrintNode,
                  onPressed: _onSaveAndPrint,
                  icon: const Icon(Icons.print, size: 16),
                  label: const Text('Save & Print'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6DDC),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(40),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        AnimatedScale(
          scale: saveContinueScale,
          duration: const Duration(milliseconds: 120),
          child: SizedBox(
            width: double.infinity,
            child: MouseRegion(
              onEnter: (_) => setState(() => _hoveredSummaryActionIndex = 1),
              onExit: (_) {
                if (_hoveredSummaryActionIndex == 1) {
                  setState(() => _hoveredSummaryActionIndex = null);
                }
              },
              child: Focus(
                onKeyEvent: (_, event) => _onSummaryActionKey(
                  event,
                  currentNode: _saveContinueNode,
                  onEnter: _onSaveAndContinue,
                ),
                child: ElevatedButton.icon(
                  focusNode: _saveContinueNode,
                  onPressed: _onSaveAndContinue,
                  icon: const Icon(Icons.save_alt, size: 16),
                  label: const Text('Save & Continue'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(40),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        AnimatedScale(
          scale: exitScale,
          duration: const Duration(milliseconds: 120),
          child: SizedBox(
            width: double.infinity,
            child: MouseRegion(
              onEnter: (_) => setState(() => _hoveredSummaryActionIndex = 2),
              onExit: (_) {
                if (_hoveredSummaryActionIndex == 2) {
                  setState(() => _hoveredSummaryActionIndex = null);
                }
              },
              child: Focus(
                onKeyEvent: (_, event) => _onSummaryActionKey(
                  event,
                  currentNode: _exitNode,
                  onEnter: _onExit,
                ),
                child: OutlinedButton.icon(
                  focusNode: _exitNode,
                  onPressed: _onExit,
                  icon: const Icon(Icons.exit_to_app, size: 16),
                  label: const Text('Exit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    side: const BorderSide(color: Color(0xFFEF4444)),
                    minimumSize: const Size.fromHeight(40),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  KeyEventResult _onSummaryActionKey(
    KeyEvent event, {
    required FocusNode currentNode,
    required VoidCallback onEnter,
  }) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_hoveredSummaryActionIndex != null) {
        setState(() => _hoveredSummaryActionIndex = null);
      }
      _moveSummaryActionFocus(currentNode, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (_hoveredSummaryActionIndex != null) {
        setState(() => _hoveredSummaryActionIndex = null);
      }
      _moveSummaryActionFocus(currentNode, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      onEnter();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _moveSummaryActionFocus(FocusNode currentNode, int delta) {
    final nodes = <FocusNode>[_savePrintNode, _saveContinueNode, _exitNode];
    final currentIndex = nodes.indexOf(currentNode);
    if (currentIndex == -1) return;

    final nextIndex = (currentIndex + delta).clamp(0, nodes.length - 1);
    nodes[nextIndex].requestFocus();
  }

  void _onSaveAndPrint() {
    if (_selectedInvoiceId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select invoice first')));
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Saved and print queued')));
  }

  void _onSaveAndContinue() {
    if (_selectedInvoiceId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select invoice first')));
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Invoice return saved')));
  }

  void _onExit() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
  }

  Widget _summaryTotalAmountBox(String value, {Color? boxBgColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          width: _summaryLabelWidth,
          child: Text(
            'Total',
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(fontWeight: FontWeight.w900, fontSize: 17),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: _summaryValueWidth,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: boxBgColor ?? Colors.white,
              border: Border.all(color: const Color(0xFF5F6368)),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                letterSpacing: -0.28,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryValueRow(
    String label,
    String value, {
    bool bold = false,
    Color? labelColor,
    Color? valueColor,
    Color? boxBgColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          width: _summaryLabelWidth,
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w900,
              fontSize: 17,
              color: labelColor ?? Colors.black,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: _summaryValueWidth,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: boxBgColor ?? Colors.white,
              border: Border.all(color: const Color(0xFF5F6368)),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.montserrat(
                fontWeight: bold ? FontWeight.w900 : FontWeight.w800,
                fontSize: 15,
                letterSpacing: -0.2,
                color: valueColor ?? Colors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryInputRow(
    String label,
    TextEditingController controller, {
    Color? boxBgColor,
    bool numeric = true,
    FocusNode? focusNode,
    FocusNode? nextFocusNode,
    bool readOnly = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          width: _summaryLabelWidth,
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(fontWeight: FontWeight.w900, fontSize: 17),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: _summaryValueWidth,
          child: Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: boxBgColor ?? Colors.white,
              border: Border.all(color: const Color(0xFF5F6368)),
              borderRadius: BorderRadius.circular(2),
            ),
            alignment: Alignment.centerRight,
            child: Theme(
              data: Theme.of(context).copyWith(
                inputDecorationTheme: const InputDecorationTheme(
                  filled: false,
                  fillColor: Colors.transparent,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                readOnly: readOnly,
                textInputAction: nextFocusNode != null
                    ? TextInputAction.next
                    : TextInputAction.done,
                keyboardType: numeric
                    ? const TextInputType.numberWithOptions(decimal: false)
                    : TextInputType.text,
                inputFormatters: numeric
                    ? [FilteringTextInputFormatter.allow(RegExp(r'\d'))]
                    : null,
                textAlign: numeric ? TextAlign.right : TextAlign.left,
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: -0.2,
                ),
                decoration: const InputDecoration(
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  filled: false,
                ),
                onSubmitted: (_) {
                  final next = nextFocusNode;
                  if (next != null && next.canRequestFocus) {
                    next.requestFocus();
                  }
                },
                onChanged: (_) {
                  if (readOnly) return;
                  setState(() {});
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: const DiagnosticsTopNav(active: AppRoutes.diagnosticsReturn),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 10),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1024),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_patientSection()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceHeaderCell extends StatelessWidget {
  const _ServiceHeaderCell(this.text, {this.textAlign = TextAlign.left});

  final String text;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Text(
        text,
        textAlign: textAlign,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ServiceDataCell extends StatelessWidget {
  const _ServiceDataCell(
    this.text, {
    this.textAlign = TextAlign.left,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w400,
  });

  final String text;
  final TextAlign textAlign;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Text(
        text,
        textAlign: textAlign,
        style: TextStyle(fontSize: fontSize, fontWeight: fontWeight),
      ),
    );
  }
}

class _ServiceSelectCell extends StatelessWidget {
  const _ServiceSelectCell({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 26,
        height: 26,
        child: Checkbox(
          value: value,
          onChanged: (v) => onChanged(v ?? false),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}


