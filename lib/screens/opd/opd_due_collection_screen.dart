import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

import '../../routes/routes.dart';
import '../../widgets/due_invoice_search_input_field.dart';
import '../../widgets/patient_search_input_field.dart';
import 'opd_top_nav.dart';

class OpdDueCollectionScreen extends StatefulWidget {
  const OpdDueCollectionScreen({super.key});

  @override
  State<OpdDueCollectionScreen> createState() => _OpdDueCollectionScreenState();
}

class _OpdDueCollectionScreenState
    extends State<OpdDueCollectionScreen> {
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
      'invoiceNo': 'OPD-2604${i + 10}',
      'date': '24-Apr-2026',
      'total': 1800 + i * 110,
      'paid': 700 + i * 90,
      'due': 1100 + i * 20,
    },
  );

  final Map<int, List<Map<String, dynamic>>> _invoiceTestsById = {
    1: [
      {
        'serial': 'OPD-100',
        'service': 'General Consultation',
        'charge': 600,
        'lessPct': 0,
        'less': 0,
        'price': 600,
      },
      {
        'serial': 'OPD-101',
        'service': 'Follow-up Visit',
        'charge': 500,
        'lessPct': 0,
        'less': 0,
        'price': 500,
      },
      {
        'serial': 'OPD-102',
        'service': 'Procedure Entry',
        'charge': 700,
        'lessPct': 0,
        'less': 0,
        'price': 700,
      },
      {
        'serial': 'OPD-103',
        'service': 'Nursing Charge',
        'charge': 450,
        'lessPct': 0,
        'less': 0,
        'price': 450,
      },
      {
        'serial': 'OPD-104',
        'service': 'Emergency Assessment',
        'charge': 1200,
        'lessPct': 0,
        'less': 0,
        'price': 1200,
      },
    ],
    2: [
      {
        'serial': 'OPD-105',
        'service': 'Doctor Review',
        'charge': 850,
        'lessPct': 0,
        'less': 0,
        'price': 850,
      },
      {
        'serial': 'OPD-106',
        'service': 'Re-check Fee',
        'charge': 950,
        'lessPct': 0,
        'less': 0,
        'price': 950,
      },
      {
        'serial': 'OPD-107',
        'service': 'BP Monitoring',
        'charge': 300,
        'lessPct': 0,
        'less': 0,
        'price': 300,
      },
    ],
    3: [
      {
        'serial': 'OPD-108',
        'service': 'Injection Charge',
        'charge': 550,
        'lessPct': 0,
        'less': 0,
        'price': 550,
      },
      {
        'serial': 'OPD-109',
        'service': 'Dressing Charge',
        'charge': 550,
        'lessPct': 0,
        'less': 0,
        'price': 550,
      },
      {
        'serial': 'OPD-110',
        'service': 'Procedure Package',
        'charge': 1200,
        'lessPct': 0,
        'less': 0,
        'price': 1200,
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
      _selectedInvoiceId = invoice['id'] as int;
      final invoiceDate = invoice['date'].toString();
      _invoiceSearchCtrl.text = invoice['invoiceNo'].toString();
      _createDateCtrl.text = invoiceDate;
      _deliveryDateCtrl.text = invoiceDate;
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

  void _removeSelectedTestRow(int index) {
    final id = _selectedInvoiceId;
    if (id == null) return;
    final rows = List<Map<String, dynamic>>.from(_invoiceTestsById[id] ?? const []);
    if (index < 0 || index >= rows.length) return;
    setState(() {
      rows.removeAt(index);
      _invoiceTestsById[id] = rows;
    });
  }

  Widget _patientSection() {
    final selected = _selectedInvoice;
    final total = (selected['total'] as num).toDouble();
    final paid = (selected['paid'] as num).toDouble();
    final due = (selected['due'] as num).toDouble();
    final collect = double.tryParse(_collectCtrl.text.trim()) ?? 0;
    final safeCollect = collect > due ? due : collect;
    final newPaid = paid + safeCollect;
    final newDue = due - safeCollect;

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'OPD Due Collection',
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
                  paid: paid,
                  due: due,
                  newPaid: newPaid,
                  newDue: newDue,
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
                          _ServiceHeaderCell(''),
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
                                _ServiceRemoveCell(
                                  onTap: () => _removeSelectedTestRow(i),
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
    required double paid,
    required double due,
    required double newPaid,
    required double newDue,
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
          _summaryTotalAmountBox(_money(total)),
          const SizedBox(height: 6),
          _summaryValueRow('Paid', _money(paid)),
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
          _summaryInputRow(
            'Collection',
            _collectCtrl,
            boxBgColor: const Color(0xFFD7F5D7),
            focusNode: _collectNode,
            nextFocusNode: _comNode,
          ),
          const SizedBox(height: 6),
          _summaryValueRow('New Paid', _money(newPaid)),
          const SizedBox(height: 6),
          _summaryValueRow(
            'New Due',
            _money(newDue),
            bold: true,
            labelColor: Colors.red,
            valueColor: Colors.red,
            boxBgColor: const Color(0xFFFFE3E3),
          ),
          const SizedBox(height: 6),
          _summaryInputRow(
            'Com',
            _comCtrl,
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
    ).showSnackBar(const SnackBar(content: Text('Due collected')));
  }

  void _onExit() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
  }

  Widget _summaryTotalAmountBox(String value) {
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
              color: Colors.white,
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
                onChanged: (_) => setState(() {}),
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
        bottom: const OpdTopNav(active: AppRoutes.opdDue),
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

class _ServiceRemoveCell extends StatelessWidget {
  const _ServiceRemoveCell({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: const Padding(
          padding: EdgeInsets.all(2),
          child: Icon(Icons.close, color: Colors.red, size: 18),
        ),
      ),
    );
  }
}



