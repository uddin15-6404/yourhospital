import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';
import '../../widgets/age_input_row.dart';
import '../../widgets/date_input_field.dart';
import '../../widgets/doctor_search_input_field.dart';
import '../../widgets/dr_ticket_search_input_field.dart';
import '../../widgets/patient_search_input_field.dart';
import '../../widgets/pc_search_input_field.dart';
import '../../widgets/test_search_results_dialog.dart';
import 'diagnostics_top_nav.dart';

class DiagnosticsInvoiceScreen extends StatefulWidget {
  const DiagnosticsInvoiceScreen({super.key});

  @override
  State<DiagnosticsInvoiceScreen> createState() =>
      _DiagnosticsInvoiceScreenState();
}

class _DiagnosticsInvoiceScreenState extends State<DiagnosticsInvoiceScreen> {
  static const List<String> _editableServiceFields = [
    'charge',
    'lessPercent',
    'less',
  ];

  final _pidCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageYCtrl = TextEditingController();
  final _ageMCtrl = TextEditingController();
  final _ageDCtrl = TextEditingController();
  String? _sex;
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _bloodCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _deliveryDateCtrl = TextEditingController();
  final _drTicketCtrl = TextEditingController();
  final _pcpCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  final _testSearchCtrl = TextEditingController();
  final _serviceNameCtrl = TextEditingController();
  final _paidCtrl = TextEditingController();
  final _comCtrl = TextEditingController();
  final _summaryLessCtrl = TextEditingController();
  final _summaryLessPercentCtrl = TextEditingController();
  final _tableVerticalCtrl = ScrollController();
  final Map<String, FocusNode> _serviceInputNodes = {};
  DateTime _dobDate = DateTime.now();
  DateTime _deliveryDate = DateTime.now();
  bool _syncingAgeDob = false;

  final _ageYNode = FocusNode();
  final _ageMNode = FocusNode();
  final _ageDNode = FocusNode();
  final _dobNode = FocusNode();
  final _sexNode = FocusNode();
  final _bloodNode = FocusNode();
  final _phoneNode = FocusNode();
  final _addressNode = FocusNode();
  final _deliveryDateNode = FocusNode();
  final _patientNameNode = FocusNode();
  final _patientSearchNode = FocusNode();
  final _drTicketSearchNode = FocusNode();
  final _doctorSearchNode = FocusNode();
  final _pcSearchNode = FocusNode();
  final _testSearchNode = FocusNode();
  final _serviceNameNode = FocusNode();
  final _summaryLessNode = FocusNode();
  final _summaryLessPercentNode = FocusNode();
  final _summaryPaidNode = FocusNode();
  final _summaryComNode = FocusNode();
  final _savePrintNode = FocusNode();
  final _saveContinueNode = FocusNode();
  final _exitNode = FocusNode();
  int? _hoveredSummaryActionIndex;

  @override
  void initState() {
    super.initState();
    _ensureMinServiceRows();
    _savePrintNode.addListener(_onSummaryActionFocusChanged);
    _saveContinueNode.addListener(_onSummaryActionFocusChanged);
    _exitNode.addListener(_onSummaryActionFocusChanged);
  }

  void _onSummaryActionFocusChanged() {
    if (!mounted) return;
    setState(() {});
  }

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

  final _doctorTickets = const [
    ('Dr. Karim', 'Ariyan Abbas', 'DT-260401', '22-Apr-2026', '500'),
    ('Dr. Arif', 'Abbas Uddin Samir', 'DT-260402', '22-Apr-2026', '700'),
    ('Dr. Luna', 'Khushi', 'DT-260403', '21-Apr-2026', '600'),
  ];

  final _doctors = const [
    ('Dr. Karim', '01711-111111', 'DR-001', 'Cardiology', 'Consultant'),
    ('Dr. Arif', '01722-222222', 'DR-002', 'Medicine', 'Assistant Professor'),
    ('Dr. Luna', '01733-333333', 'DR-003', 'Gynecology', 'Consultant'),
  ];

  final _pcs = const [
    ('PC One', '01755-100100', 'PC-001', 'Referral', 'Coordinator'),
    ('PC Two', '01755-200200', 'PC-002', 'Referral', 'Coordinator'),
    ('PC Three', '01755-300300', 'PC-003', 'Referral', 'Coordinator'),
  ];

  final _tests = const [
    ('CBC', 'Hematology', 'LT-100', 'Lab Test', 'Jan 01, 2026'),
    ('Blood Sugar', 'Biochemistry', 'LT-101', 'Lab Test', 'Jan 01, 2026'),
    ('Serum Creatinine', 'Biochemistry', 'LT-102', 'Lab Test', 'Jan 01, 2026'),
    ('Urine R/E', 'Microbiology', 'LT-103', 'Lab Test', 'Jan 01, 2026'),
    ('Lipid Profile', 'Biochemistry', 'LT-104', 'Lab Test', 'Jan 01, 2026'),
  ];
  final Map<String, double> _testChargeCatalog = const {
    'LT-100': 600,
    'LT-101': 500,
    'LT-102': 700,
    'LT-103': 450,
    'LT-104': 1200,
  };

  final List<Map<String, String>> _serviceRows = [
    {
      'id': 'LT-100',
      'service': 'CBC',
      'charge': '600',
      'lessPercent': '0',
      'less': '0',
      'price': '600',
    },
    {
      'id': 'LT-101',
      'service': 'Blood Sugar',
      'charge': '500',
      'lessPercent': '0',
      'less': '0',
      'price': '500',
    },
    {
      'id': 'LT-102',
      'service': 'Serum Creatinine',
      'charge': '700',
      'lessPercent': '0',
      'less': '0',
      'price': '700',
    },
    {
      'id': 'LT-103',
      'service': 'Urine R/E',
      'charge': '450',
      'lessPercent': '0',
      'less': '0',
      'price': '450',
    },
    {
      'id': 'LT-104',
      'service': 'Lipid Profile',
      'charge': '1200',
      'lessPercent': '0',
      'less': '0',
      'price': '1200',
    },
  ];
  static const int _minServiceRows = 11;

  @override
  void dispose() {
    _pidCtrl.dispose();
    _nameCtrl.dispose();
    _ageYCtrl.dispose();
    _ageMCtrl.dispose();
    _ageDCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _bloodCtrl.dispose();
    _dobCtrl.dispose();
    _deliveryDateCtrl.dispose();
    _drTicketCtrl.dispose();
    _pcpCtrl.dispose();
    _doctorCtrl.dispose();
    _testSearchCtrl.dispose();
    _serviceNameCtrl.dispose();
    _paidCtrl.dispose();
    _comCtrl.dispose();
    _summaryLessCtrl.dispose();
    _summaryLessPercentCtrl.dispose();
    _tableVerticalCtrl.dispose();
    for (final node in _serviceInputNodes.values) {
      node.dispose();
    }
    _serviceInputNodes.clear();
    _ageYNode.dispose();
    _ageMNode.dispose();
    _ageDNode.dispose();
    _dobNode.dispose();
    _sexNode.dispose();
    _bloodNode.dispose();
    _phoneNode.dispose();
    _addressNode.dispose();
    _deliveryDateNode.dispose();
    _patientNameNode.dispose();
    _patientSearchNode.dispose();
    _drTicketSearchNode.dispose();
    _doctorSearchNode.dispose();
    _pcSearchNode.dispose();
    _testSearchNode.dispose();
    _serviceNameNode.dispose();
    _summaryLessNode.dispose();
    _summaryLessPercentNode.dispose();
    _summaryPaidNode.dispose();
    _summaryComNode.dispose();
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
    floatingLabelBehavior: compact
        ? FloatingLabelBehavior.auto
        : FloatingLabelBehavior.auto,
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

  Widget _patientSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Diagnostic Invoice',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F6DDC),
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: PatientSearchInputField(
                      controller: _pidCtrl,
                      focusNode: _patientSearchNode,
                      autofocus: true,
                      nextFocusOnEmpty: _drTicketSearchNode,
                      decoration: _decoration(
                        'Patient Search',
                        suffix: const Icon(Icons.search, size: 20),
                        compact: true,
                      ),
                      patients: _patients,
                      onSelect: _selectPatient,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DrTicketSearchInputField(
                      controller: _drTicketCtrl,
                      focusNode: _drTicketSearchNode,
                      nextFocusOnEmpty: _doctorSearchNode,
                      decoration: _decoration(
                        'Doctor Ticket Search',
                        suffix: const Icon(Icons.search, size: 20),
                        compact: true,
                      ),
                      tickets: _doctorTickets,
                      onSelect: _selectDoctorTicket,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DoctorSearchInputField(
                      controller: _doctorCtrl,
                      focusNode: _doctorSearchNode,
                      nextFocusOnEmpty: _pcSearchNode,
                      decoration: _decoration(
                        'Consultant Doctor Search',
                        suffix: const Icon(Icons.search, size: 20),
                        compact: true,
                      ),
                      doctors: _doctors,
                      onSelect: _selectDoctor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PcSearchInputField(
                      controller: _pcpCtrl,
                      focusNode: _pcSearchNode,
                      nextFocusOnEmpty: _patientNameNode,
                      decoration: _decoration(
                        'PC Search',
                        suffix: const Icon(Icons.search, size: 20),
                        compact: true,
                      ),
                      pcs: _pcs,
                      onSelect: _selectPc,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _nameCtrl,
                      focusNode: _patientNameNode,
                      textInputAction: TextInputAction.next,
                      decoration: _decoration('Patient Name'),
                      onSubmitted: (_) => _ageYNode.requestFocus(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: AgeInputRow(
                      yearCtrl: _ageYCtrl,
                      monthCtrl: _ageMCtrl,
                      dayCtrl: _ageDCtrl,
                      yearNode: _ageYNode,
                      monthNode: _ageMNode,
                      dayNode: _ageDNode,
                      decoration: (label) => _decoration(label),
                      onChanged: _onAgeChanged,
                      nextFocus: _dobNode,
                      labelText: 'Age',
                      labelStyle: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 135,
                    child: DateInputField(
                      label: 'DOB',
                      controller: _dobCtrl,
                      focusNode: _dobNode,
                      nextFocus: _sexNode,
                      initialDate: _dobDate,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(DateTime.now().year + 2),
                      onChanged: _onDobChanged,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(flex: 1, child: _sexField()),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  SizedBox(width: 135, child: _bloodGroupField()),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 170,
                    child: TextField(
                      controller: _contactCtrl,
                      focusNode: _phoneNode,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      onSubmitted: (_) => _addressNode.requestFocus(),
                      decoration: _decoration(
                        'Phone',
                      ).copyWith(counterText: ''),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _addressCtrl,
                      focusNode: _addressNode,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _deliveryDateNode.requestFocus(),
                      maxLines: 1,
                      decoration: _decoration('Address'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 165,
                    child: DateInputField(
                      label: 'Delivery Date',
                      controller: _deliveryDateCtrl,
                      focusNode: _deliveryDateNode,
                      nextFocus: _testSearchNode,
                      initialDate: _deliveryDate,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(DateTime.now().year + 2),
                      onChanged: (d) => setState(() => _deliveryDate = d),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              _serviceTable(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _serviceTable() {
    final total = _serviceRows.fold<double>(
      0,
      (sum, row) => sum + _toNum(row['price']),
    );
    if (_summaryLessCtrl.text.trim().isEmpty &&
        _summaryLessPercentCtrl.text.trim().isEmpty) {
      _summaryLessCtrl.text = '0';
      _summaryLessPercentCtrl.text = '0';
    }
    final less = _toNum(_summaryLessCtrl.text);
    final payable = total - less;
    final paid = _toNum(_paidCtrl.text);
    final due = payable - paid;
    const tableViewportHeight = 340.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SearchInputField(
                      controller: _testSearchCtrl,
                      focusNode: _testSearchNode,
                      nextFocusOnEmpty: _serviceNameNode,
                      decoration: _decoration(
                        'Test Search',
                        compact: true,
                        suffix: IconButton(
                          icon: const Icon(Icons.search, size: 20),
                          onPressed: () => SearchInputField.openSearchDialog(
                            context: context,
                            controller: _testSearchCtrl,
                            items: _tests,
                            onSelect: _selectTest,
                            fieldFocusNode: _testSearchNode,
                            dialogBuilder: _buildTestSearchDialog,
                          ),
                        ),
                      ),
                      items: _tests,
                      onSelect: _selectTest,
                      dialogBuilder: _buildTestSearchDialog,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _serviceNameCtrl,
                      focusNode: _serviceNameNode,
                      textInputAction: TextInputAction.done,
                      decoration: _decoration('Service Name', compact: true),
                      onSubmitted: _onServiceNameSubmitted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Container(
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
                                horizontalInside: BorderSide(
                                  color: Color(0xFF5F6368),
                                ),
                                verticalInside: BorderSide(
                                  color: Color(0xFF5F6368),
                                ),
                              ),
                              defaultVerticalAlignment:
                                  TableCellVerticalAlignment.middle,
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
                                    _ServiceHeaderCell(
                                      'Charge',
                                      textAlign: TextAlign.right,
                                    ),
                                    _ServiceHeaderCell(
                                      'Less %',
                                      textAlign: TextAlign.right,
                                    ),
                                    _ServiceHeaderCell(
                                      'Less',
                                      textAlign: TextAlign.right,
                                    ),
                                    _ServiceHeaderCell(
                                      'Price',
                                      textAlign: TextAlign.right,
                                    ),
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
                            thumbColor: WidgetStateProperty.resolveWith((
                              states,
                            ) {
                              if (states.contains(WidgetState.dragged)) {
                                return const Color(0xFF2F6FED);
                              }
                              return const Color(0xFF7FA4E8);
                            }),
                            trackColor: const WidgetStatePropertyAll(
                              Color(0xFFEAF1FF),
                            ),
                            trackBorderColor: const WidgetStatePropertyAll(
                              Color(0xFFBFD1F3),
                            ),
                          ),
                          child: Scrollbar(
                            controller: _tableVerticalCtrl,
                            thumbVisibility: true,
                            trackVisibility: true,
                            child: SingleChildScrollView(
                              controller: _tableVerticalCtrl,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: FocusTraversalGroup(
                                  policy: OrderedTraversalPolicy(),
                                  child: Table(
                                    border: const TableBorder(
                                      horizontalInside: BorderSide(
                                        color: Color(0xFF5F6368),
                                      ),
                                      verticalInside: BorderSide(
                                        color: Color(0xFF5F6368),
                                      ),
                                    ),
                                    defaultVerticalAlignment:
                                        TableCellVerticalAlignment.middle,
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
                                      ..._serviceRows.asMap().entries.map((
                                        entry,
                                      ) {
                                        final rowIndex = entry.key;
                                        final row = entry.value;
                                        final isEmptyRow = _isServiceRowEmpty(
                                          row,
                                        );
                                        final chargeKey = _serviceFieldKey(
                                          rowIndex,
                                          'charge',
                                        );
                                        final lessPercentKey = _serviceFieldKey(
                                          rowIndex,
                                          'lessPercent',
                                        );
                                        final lessKey = _serviceFieldKey(
                                          rowIndex,
                                          'less',
                                        );
                                        final nextRowChargeKey =
                                            rowIndex + 1 < _serviceRows.length
                                            ? _serviceFieldKey(
                                                rowIndex + 1,
                                                'charge',
                                              )
                                            : null;
                                        return TableRow(
                                          children: [
                                            _ServiceDataCell(row['id'] ?? ''),
                                            _ServiceDataCell(
                                              row['service'] ?? '',
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            _ServiceEditableCell(
                                              fieldKey: chargeKey,
                                              value: row['charge'] ?? '',
                                              allowDecimal: false,
                                              focusNode: _serviceInputNode(
                                                chargeKey,
                                              ),
                                              nextFocusNode: _serviceInputNode(
                                                lessPercentKey,
                                              ),
                                              onArrowKey:
                                                  _handleServiceCellArrowKey,
                                              textAlign: TextAlign.right,
                                              onChanged: (v) {
                                                setState(() {
                                                  row['charge'] = v;
                                                  _recalculateRow(
                                                    row,
                                                    changed: 'charge',
                                                  );
                                                });
                                              },
                                            ),
                                            _ServiceEditableCell(
                                              fieldKey: lessPercentKey,
                                              value: row['lessPercent'] ?? '',
                                              allowDecimal: true,
                                              focusNode: _serviceInputNode(
                                                lessPercentKey,
                                              ),
                                              nextFocusNode: _serviceInputNode(
                                                lessKey,
                                              ),
                                              onArrowKey:
                                                  _handleServiceCellArrowKey,
                                              textAlign: TextAlign.right,
                                              onChanged: (v) {
                                                setState(() {
                                                  row['lessPercent'] = v;
                                                  _recalculateRow(
                                                    row,
                                                    changed: 'lessPercent',
                                                  );
                                                });
                                              },
                                            ),
                                            _ServiceEditableCell(
                                              fieldKey: lessKey,
                                              value: row['less'] ?? '',
                                              allowDecimal: false,
                                              focusNode: _serviceInputNode(
                                                lessKey,
                                              ),
                                              nextFocusNode:
                                                  nextRowChargeKey == null
                                                  ? _summaryLessNode
                                                  : _serviceInputNode(
                                                      nextRowChargeKey,
                                                    ),
                                              onArrowKey:
                                                  _handleServiceCellArrowKey,
                                              textAlign: TextAlign.right,
                                              onChanged: (v) {
                                                setState(() {
                                                  row['less'] = v;
                                                  _recalculateRow(
                                                    row,
                                                    changed: 'less',
                                                  );
                                                });
                                              },
                                            ),
                                            _ServiceDataCell(
                                              row['price'] ?? '',
                                              textAlign: TextAlign.right,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            isEmptyRow
                                                ? const _ServiceDataCell('')
                                                : _ServiceRemoveCell(
                                                    onTap: () =>
                                                        _removeServiceRow(
                                                          rowIndex,
                                                        ),
                                                  ),
                                          ],
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 210,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF5F6368)),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                _summaryTotalAmountBox(_numToText(total)),
                const SizedBox(height: 6),
                _summaryInputRow(
                  'Less',
                  _summaryLessCtrl,
                  focusNode: _summaryLessNode,
                  nextFocusNode: _summaryLessPercentNode,
                  onChanged: _onSummaryLessChanged,
                ),
                const SizedBox(height: 6),
                _summaryInputRow(
                  'Less %',
                  _summaryLessPercentCtrl,
                  focusNode: _summaryLessPercentNode,
                  nextFocusNode: _summaryPaidNode,
                  allowDecimal: true,
                  onChanged: _onSummaryLessPercentChanged,
                ),
                const SizedBox(height: 6),
                _summaryValueRow('Payable', _numToText(payable)),
                const SizedBox(height: 6),
                _summaryInputRow(
                  'Paid',
                  _paidCtrl,
                  focusNode: _summaryPaidNode,
                  nextFocusNode: _summaryComNode,
                  boxBgColor: const Color(0xFFD7F5D7),
                ),
                const SizedBox(height: 6),
                _summaryValueRow(
                  'Due',
                  _numToText(due < 0 ? 0.0 : due),
                  bold: true,
                  labelColor: Colors.red,
                  valueColor: Colors.red,
                  boxBgColor: Color(0xFFFFE3E3),
                ),
                const SizedBox(height: 6),
                _summaryInputRow(
                  'Com',
                  _comCtrl,
                  focusNode: _summaryComNode,
                  nextFocusNode: _savePrintNode,
                  numeric: false,
                ),
                const SizedBox(height: 10),
                _summaryActionButtons(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryTotalAmountBox(String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            'Total',
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 90,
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
          width: 72,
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
          width: 90,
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
    ValueChanged<String>? onChanged,
    FocusNode? focusNode,
    FocusNode? nextFocusNode,
    Color? boxBgColor,
    bool numeric = true,
    bool allowDecimal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w900,
              fontSize: 17,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 90,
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
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                ),
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textInputAction: nextFocusNode != null
                    ? TextInputAction.next
                    : TextInputAction.done,
                keyboardType: numeric
                    ? TextInputType.numberWithOptions(decimal: allowDecimal)
                    : TextInputType.text,
                inputFormatters: numeric
                    ? [
                        FilteringTextInputFormatter.allow(
                          allowDecimal
                              ? RegExp(r'^\d*\.?\d{0,2}$')
                              : RegExp(r'\d'),
                        ),
                      ]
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
                onTap: () => _selectAllControllerText(controller),
                onSubmitted: (_) {
                  if (nextFocusNode != null) {
                    nextFocusNode.requestFocus();
                    return;
                  }
                  FocusScope.of(context).unfocus();
                },
                onChanged: onChanged ?? (_) => setState(() {}),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryActionButtons() {
    final isSavePrintActive =
        _savePrintNode.hasFocus || _hoveredSummaryActionIndex == 0;
    final isSaveContinueActive =
        _saveContinueNode.hasFocus || _hoveredSummaryActionIndex == 1;
    final isExitActive = _exitNode.hasFocus || _hoveredSummaryActionIndex == 2;
    final hasAnyActive =
        isSavePrintActive || isSaveContinueActive || isExitActive;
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
      _moveSummaryActionFocus(currentNode, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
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

  void _onSaveAndPrint() {}

  void _onSaveAndContinue() {}

  void _onExit() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
  }

  void _onSummaryLessChanged(String value) {
    final total = _serviceRows.fold<double>(
      0,
      (sum, row) => sum + _toNum(row['price']),
    );
    final less = _toNum(value);
    final percent = total == 0 ? 0.0 : (less * 100) / total;
    _summaryLessPercentCtrl.text = _percentToText(percent);
    _summaryLessPercentCtrl.selection = TextSelection.collapsed(
      offset: _summaryLessPercentCtrl.text.length,
    );
    setState(() {});
  }

  void _onSummaryLessPercentChanged(String value) {
    final total = _serviceRows.fold<double>(
      0,
      (sum, row) => sum + _toNum(row['price']),
    );
    final percent = _toNum(value);
    final less = (total * percent) / 100;
    _summaryLessCtrl.text = _numToText(less);
    _summaryLessCtrl.selection = TextSelection.collapsed(
      offset: _summaryLessCtrl.text.length,
    );
    setState(() {});
  }

  Future<void> _buildTestSearchDialog({
    required BuildContext context,
    required TextEditingController controller,
    required List<TestItem> items,
    required void Function(int index) onSelect,
    required List<IndexedTestItem> matches,
  }) async {
    final priceByServiceId = _buildPriceByServiceId();

    final picked = await showDialog<int>(
      context: context,
      builder: (_) => TestSearchResultsDialog(
        controller: controller,
        items: items,
        matches: matches,
        priceByServiceId: priceByServiceId,
      ),
    );

    if (picked != null && picked >= 0 && picked < items.length) {
      onSelect(picked);
    }
  }

  void _selectPatient(int index) {
    final p = _patients[index];
    final parsedDob = _tryParseDob(p.$5);
    setState(() {
      _pidCtrl.text = p.$3;
      _nameCtrl.text = p.$1;
      _contactCtrl.text = p.$2 == 'N/A' ? '' : p.$2;
      _addressCtrl.text = p.$4 == 'N/A' ? '' : p.$4;
      if (parsedDob != null) {
        _dobDate = parsedDob;
        _dobCtrl.text = _formatDate(parsedDob);
        _updateAgeFromDob(parsedDob);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _drTicketSearchNode.requestFocus();
    });
  }

  void _selectDoctorTicket(int index) {
    final t = _doctorTickets[index];
    setState(() {
      _drTicketCtrl.text = t.$3;
      _doctorCtrl.text = t.$1;
      if (_nameCtrl.text.trim().isEmpty) {
        _nameCtrl.text = t.$2;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _doctorSearchNode.requestFocus();
    });
  }

  void _selectDoctor(int index) {
    final d = _doctors[index];
    setState(() => _doctorCtrl.text = '${d.$3} (${d.$1})');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pcSearchNode.requestFocus();
    });
  }

  void _selectPc(int index) {
    final pc = _pcs[index];
    setState(() => _pcpCtrl.text = '${pc.$3} (${pc.$1})');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _patientNameNode.requestFocus();
    });
  }

  void _selectTest(int index) {
    final t = _tests[index];
    final charge = _chargeForServiceId(t.$3);
    setState(() {
      _testSearchCtrl.clear();
      _serviceNameCtrl.clear();
      _insertOrAppendServiceRow({
        'id': t.$3,
        'service': t.$1,
        'charge': charge,
        'lessPercent': '0',
        'less': '0',
        'price': charge,
      });
    });
    _scrollServiceTableToBottom();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _testSearchNode.requestFocus();
    });
  }

  void _addManualServiceFromInput() {
    final name = _serviceNameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _insertOrAppendServiceRow({
        'id': '',
        'service': name,
        'charge': '0',
        'lessPercent': '0',
        'less': '0',
        'price': '0',
      });
      _serviceNameCtrl.clear();
    });
    _scrollServiceTableToBottom();
  }

  void _onServiceNameSubmitted(String _) {
    final name = _serviceNameCtrl.text.trim();
    if (name.isEmpty) {
      _summaryLessNode.requestFocus();
      return;
    }
    _addManualServiceFromInput();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _serviceNameNode.requestFocus();
    });
  }

  Map<String, String> _emptyServiceRow() => {
    'id': '',
    'service': '',
    'charge': '',
    'lessPercent': '',
    'less': '',
    'price': '',
  };

  bool _isServiceRowEmpty(Map<String, String> row) {
    return (row['id']?.trim().isEmpty ?? true) &&
        (row['service']?.trim().isEmpty ?? true) &&
        (row['charge']?.trim().isEmpty ?? true) &&
        (row['lessPercent']?.trim().isEmpty ?? true) &&
        (row['less']?.trim().isEmpty ?? true) &&
        (row['price']?.trim().isEmpty ?? true);
  }

  void _ensureMinServiceRows() {
    while (_serviceRows.length < _minServiceRows) {
      _serviceRows.add(_emptyServiceRow());
    }
    if (_serviceRows.isEmpty || !_isServiceRowEmpty(_serviceRows.last)) {
      _serviceRows.add(_emptyServiceRow());
    }
  }

  void _insertOrAppendServiceRow(Map<String, String> row) {
    final targetIndex = _serviceRows.indexWhere(_isServiceRowEmpty);
    if (targetIndex == -1) {
      _serviceRows.add(row);
    } else {
      _serviceRows[targetIndex] = row;
    }
    _ensureMinServiceRows();
  }

  void _scrollServiceTableToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_tableVerticalCtrl.hasClients) return;
      _tableVerticalCtrl.animateTo(
        0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  void _scrollServiceTableToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_tableVerticalCtrl.hasClients) return;
      final maxScroll = _tableVerticalCtrl.position.maxScrollExtent;
      _tableVerticalCtrl.animateTo(
        maxScroll,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  String _chargeForServiceId(String serviceId) {
    final catalogCharge = _testChargeCatalog[serviceId];
    if (catalogCharge != null) {
      return _numToText(catalogCharge);
    }
    for (final row in _serviceRows) {
      if (row['id'] == serviceId) {
        final charge = row['charge']?.trim() ?? '';
        if (charge.isNotEmpty) return charge;
      }
    }
    return '0';
  }

  Map<String, String> _buildPriceByServiceId() {
    final prices = <String, String>{
      for (final entry in _testChargeCatalog.entries)
        entry.key: _numToText(entry.value),
    };
    for (final row in _serviceRows) {
      final id = row['id']?.trim() ?? '';
      final charge = row['charge']?.trim() ?? '';
      if (id.isNotEmpty && charge.isNotEmpty) {
        prices[id] = charge;
      }
    }
    return prices;
  }

  FocusNode _serviceInputNode(String key) {
    return _serviceInputNodes.putIfAbsent(key, FocusNode.new);
  }

  String _serviceFieldKey(int rowIndex, String field) {
    final row = _serviceRows[rowIndex];
    final rowToken = (row['id']?.trim().isNotEmpty ?? false)
        ? row['id']!.trim()
        : 'row$rowIndex';
    return '$rowIndex-$rowToken-$field';
  }

  bool _handleServiceCellArrowKey(
    String fieldKey,
    LogicalKeyboardKey pressedKey,
  ) {
    final parsed = _parseServiceFieldKey(fieldKey);
    if (parsed == null || _serviceRows.isEmpty) return false;

    var targetRow = parsed.$1;
    var targetColumn = parsed.$2;

    if (pressedKey == LogicalKeyboardKey.arrowUp) {
      targetRow -= 1;
    } else if (pressedKey == LogicalKeyboardKey.arrowDown) {
      targetRow += 1;
    } else if (pressedKey == LogicalKeyboardKey.arrowLeft) {
      targetColumn -= 1;
    } else if (pressedKey == LogicalKeyboardKey.arrowRight) {
      targetColumn += 1;
    } else {
      return false;
    }

    if (targetRow < 0 || targetRow >= _serviceRows.length) return false;
    if (targetColumn < 0 || targetColumn >= _editableServiceFields.length) {
      return false;
    }

    final targetField = _editableServiceFields[targetColumn];
    final targetKey = _serviceFieldKey(targetRow, targetField);
    _serviceInputNode(targetKey).requestFocus();
    return true;
  }

  (int, int)? _parseServiceFieldKey(String fieldKey) {
    final match = RegExp(
      r'^(\d+)-.+-(charge|lessPercent|less)$',
    ).firstMatch(fieldKey);
    if (match == null) return null;

    final rowIndex = int.tryParse(match.group(1) ?? '');
    final columnIndex = _editableServiceFields.indexOf(match.group(2) ?? '');
    if (rowIndex == null || columnIndex == -1) return null;
    return (rowIndex, columnIndex);
  }

  void _removeServiceRow(int index) {
    if (index < 0 || index >= _serviceRows.length) return;
    for (final node in _serviceInputNodes.values) {
      node.dispose();
    }
    _serviceInputNodes.clear();
    setState(() {
      _serviceRows.removeAt(index);
      _ensureMinServiceRows();
    });
    _scrollServiceTableToTop();
  }

  double _toNum(String? value) {
    return double.tryParse((value ?? '').trim()) ?? 0;
  }

  void _selectAllControllerText(TextEditingController controller) {
    if (controller.text.isEmpty) return;
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
  }

  String _numToText(double value) {
    return value.round().toString();
  }

  String _percentToText(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _recalculateRow(Map<String, String> row, {required String changed}) {
    final charge = _toNum(row['charge']);
    var lessPercent = _toNum(row['lessPercent']);
    var less = _toNum(row['less']);

    if (changed == 'charge' || changed == 'lessPercent') {
      less = (charge * lessPercent) / 100;
      row['less'] = _numToText(less);
    } else if (changed == 'less') {
      lessPercent = charge == 0 ? 0 : (less * 100) / charge;
      row['lessPercent'] = _percentToText(lessPercent);
    }

    final price = charge - less;
    row['price'] = _numToText(price < 0 ? 0 : price);
  }

  DateTime? _tryParseDob(String text) {
    try {
      final parts = text.replaceAll(',', '').split(' ');
      if (parts.length != 3) return null;
      final month = _monthNames.indexWhere((m) => m == parts[0]);
      final day = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (month == -1 || day == null || year == null) return null;
      return DateTime(year, month + 1, day);
    } catch (_) {
      return null;
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}-${_monthNames[date.month - 1]}-${date.year}';

  void _updateAgeFromDob(DateTime dob) {
    final today = DateTime.now();
    int years = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      years--;
    }
    final afterYears = DateTime(dob.year + years, dob.month, dob.day);
    int months = today.month - afterYears.month;
    if (today.day < afterYears.day) {
      months--;
    }
    if (months < 0) months += 12;
    final afterMonths = DateTime(
      afterYears.year,
      afterYears.month + months,
      afterYears.day,
    );
    final days = today.difference(afterMonths).inDays;
    _syncingAgeDob = true;
    _ageYCtrl.text = years.toString();
    _ageMCtrl.text = months.toString();
    _ageDCtrl.text = days.toString();
    _syncingAgeDob = false;
  }

  void _onAgeChanged() {
    if (_syncingAgeDob) return;

    final years = int.tryParse(_ageYCtrl.text.trim()) ?? 0;
    final months = int.tryParse(_ageMCtrl.text.trim()) ?? 0;
    final days = int.tryParse(_ageDCtrl.text.trim()) ?? 0;

    final today = DateTime.now();
    var dob = DateTime(today.year - years, today.month, today.day);
    dob = DateTime(dob.year, dob.month - months, dob.day);
    dob = dob.subtract(Duration(days: days));

    _syncingAgeDob = true;
    setState(() => _dobDate = dob);
    _syncingAgeDob = false;
  }

  void _onDobChanged(DateTime date) {
    setState(() => _dobDate = date);
    _updateAgeFromDob(date);
  }

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _sexOptions = ['Male', 'Female', 'Other'];
  static const _bloodOptions = [
    'Not Available',
    'A(+)',
    'A (-)',
    'B (+)',
    'B (-)',
    'AB(+)',
    'AB (-)',
    'O(+)',
    'O (-)',
  ];

  Widget _sexField() {
    return SizedBox(
      height: 40,
      child: DropdownButtonFormField<String>(
        focusNode: _sexNode,
        initialValue: _sex,
        isExpanded: true,
        style: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF1F2937),
        ),
        decoration: const InputDecoration(
          labelText: 'Sex',
          labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: OutlineInputBorder(),
        ),
        items: _sexOptions
            .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
            .toList(),
        onChanged: (value) {
          setState(() => _sex = value);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _bloodNode.requestFocus();
          });
        },
      ),
    );
  }

  Widget _bloodGroupField() {
    final value = _bloodCtrl.text.trim().isEmpty
        ? null
        : _bloodCtrl.text.trim();
    return SizedBox(
      height: 40,
      child: DropdownButtonFormField<String>(
        focusNode: _bloodNode,
        initialValue: value,
        isExpanded: true,
        style: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF1F2937),
        ),
        decoration: const InputDecoration(
          labelText: 'Blood Group',
          labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          border: OutlineInputBorder(),
        ),
        items: _bloodOptions
            .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
            .toList(),
        onChanged: (v) {
          setState(() => _bloodCtrl.text = v ?? '');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _phoneNode.requestFocus();
          });
        },
      ),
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
        bottom: const DiagnosticsTopNav(active: AppRoutes.diagnostics),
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

class _ServiceEditableCell extends StatelessWidget {
  const _ServiceEditableCell({
    required this.fieldKey,
    required this.value,
    required this.allowDecimal,
    required this.focusNode,
    this.nextFocusNode,
    this.onArrowKey,
    required this.onChanged,
    this.textAlign = TextAlign.left,
  });

  final String fieldKey;
  final String value;
  final bool allowDecimal;
  final FocusNode focusNode;
  final FocusNode? nextFocusNode;
  final bool Function(String fieldKey, LogicalKeyboardKey pressedKey)?
  onArrowKey;
  final ValueChanged<String> onChanged;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return _ServiceEditableField(
      fieldKey: fieldKey,
      value: value,
      allowDecimal: allowDecimal,
      focusNode: focusNode,
      nextFocusNode: nextFocusNode,
      onArrowKey: onArrowKey,
      onChanged: onChanged,
      textAlign: textAlign,
    );
  }
}

class _ServiceEditableField extends StatefulWidget {
  const _ServiceEditableField({
    required this.fieldKey,
    required this.value,
    required this.allowDecimal,
    required this.focusNode,
    this.nextFocusNode,
    this.onArrowKey,
    required this.onChanged,
    required this.textAlign,
  });

  final String fieldKey;
  final String value;
  final bool allowDecimal;
  final FocusNode focusNode;
  final FocusNode? nextFocusNode;
  final bool Function(String fieldKey, LogicalKeyboardKey pressedKey)?
  onArrowKey;
  final ValueChanged<String> onChanged;
  final TextAlign textAlign;

  @override
  State<_ServiceEditableField> createState() => _ServiceEditableFieldState();
}

class _ServiceEditableFieldState extends State<_ServiceEditableField> {
  late final TextEditingController _controller;
  bool _skipAutoSelectOnNextFocus = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    widget.focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _ServiceEditableField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocusChange);
      widget.focusNode.addListener(_handleFocusChange);
    }
    if (widget.focusNode.hasFocus) return;
    if (_controller.text == widget.value) return;
    _controller.text = widget.value;
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChange);
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (widget.focusNode.hasFocus) {
      if (_skipAutoSelectOnNextFocus) {
        _skipAutoSelectOnNextFocus = false;
        return;
      }
      _selectAllText();
    }
  }

  void _selectAllText() {
    if (_controller.text.isEmpty) return;
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          final key = event.logicalKey;
          final isArrowKey =
              key == LogicalKeyboardKey.arrowUp ||
              key == LogicalKeyboardKey.arrowDown ||
              key == LogicalKeyboardKey.arrowLeft ||
              key == LogicalKeyboardKey.arrowRight;
          if (!isArrowKey) return KeyEventResult.ignored;

          final handled =
              widget.onArrowKey?.call(widget.fieldKey, key) ?? false;
          return handled ? KeyEventResult.handled : KeyEventResult.ignored;
        },
        child: Listener(
          onPointerDown: (_) {
            _skipAutoSelectOnNextFocus = true;
          },
          child: TextFormField(
            key: ValueKey(widget.fieldKey),
            controller: _controller,
            focusNode: widget.focusNode,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.numberWithOptions(
              decimal: widget.allowDecimal,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                widget.allowDecimal
                    ? RegExp(r'^\d*\.?\d{0,2}$')
                    : RegExp(r'\d'),
              ),
            ],
            textAlign: widget.textAlign,
            decoration: const InputDecoration(
              isDense: true,
              isCollapsed: true,
              filled: false,
              fillColor: Colors.transparent,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onFieldSubmitted: (_) {
              final next = widget.nextFocusNode;
              if (next != null) {
                next.requestFocus();
                return;
              }
              FocusScope.of(context).nextFocus();
            },
            onChanged: widget.onChanged,
          ),
        ),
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


