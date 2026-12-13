import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';
import '../../widgets/patient_search_input_field.dart';
import 'diagnostics_top_nav.dart';

class DiagnosticsReprintScreen extends StatefulWidget {
  const DiagnosticsReprintScreen({super.key});

  @override
  State<DiagnosticsReprintScreen> createState() =>
      _DiagnosticsReprintScreenState();
}

class _DiagnosticsReprintScreenState extends State<DiagnosticsReprintScreen> {
  final _invoiceSearchCtrl = TextEditingController();
  final _pidCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _sexCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _bloodCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _deliveryDateCtrl = TextEditingController();
  final _pcpCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  final _comCtrl = TextEditingController();
  final _summaryLessCtrl = TextEditingController();
  final _summaryLessPercentCtrl = TextEditingController();
  final _tableVerticalCtrl = ScrollController();

  final _invoiceSearchNode = FocusNode();
  final _printNode = FocusNode();
  final _resetNode = FocusNode();
  final _exitNode = FocusNode();
  int? _hoveredSummaryActionIndex;
  final _invoiceRecords = const <Map<String, String>>[
    {
      'invoice': 'INV-DIA-260401-001',
      'pid': 'P-260101-001',
      'name': 'Ariyan Abbas',
      'doctor': 'Dr. Farhan Islam',
      'pcp': 'PC-101 / Rahim',
      'contact': '017421842985',
      'address': 'Balco Trade Center',
      'dob': 'Jan 01, 2001',
      'sex': 'Male',
      'blood': 'B+',
      'delivery': '26-Apr-2026',
      'com': 'Urgent',
    },
    {
      'invoice': 'INV-DIA-260401-002',
      'pid': 'P-251118-262',
      'name': 'Abbas Uddin Samir',
      'doctor': 'Dr. Nusrat Jahan',
      'pcp': 'PC-112 / Hasan',
      'contact': '01742145845',
      'address': 'Balco Trade Center',
      'dob': 'Nov 18, 2000',
      'sex': 'Male',
      'blood': 'O+',
      'delivery': '26-Apr-2026',
      'com': 'Normal',
    },
    {
      'invoice': 'INV-DIA-260401-003',
      'pid': 'P-251115-261',
      'name': 'Khushi',
      'doctor': 'Dr. Tania Karim',
      'pcp': 'PC-115 / Sajal',
      'contact': 'N/A',
      'address': 'N/A',
      'dob': 'Nov 15, 2005',
      'sex': 'Female',
      'blood': 'A+',
      'delivery': '27-Apr-2026',
      'com': 'Routine',
    },
  ];

  @override
  void initState() {
    super.initState();
    _ensureMinServiceRows();
    _printNode.addListener(_onSummaryActionFocusChanged);
    _resetNode.addListener(_onSummaryActionFocusChanged);
    _exitNode.addListener(_onSummaryActionFocusChanged);
    _summaryLessCtrl.text = '0';
    _summaryLessPercentCtrl.text = '0';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _invoiceSearchNode.requestFocus();
      }
    });
  }

  void _onSummaryActionFocusChanged() {
    if (!mounted) return;
    setState(() {});
  }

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
    _invoiceSearchCtrl.dispose();
    _pidCtrl.dispose();
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _sexCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _bloodCtrl.dispose();
    _dobCtrl.dispose();
    _deliveryDateCtrl.dispose();
    _pcpCtrl.dispose();
    _doctorCtrl.dispose();
    _comCtrl.dispose();
    _summaryLessCtrl.dispose();
    _summaryLessPercentCtrl.dispose();
    _tableVerticalCtrl.dispose();
    _invoiceSearchNode.dispose();
    _printNode.removeListener(_onSummaryActionFocusChanged);
    _resetNode.removeListener(_onSummaryActionFocusChanged);
    _exitNode.removeListener(_onSummaryActionFocusChanged);
    _printNode.dispose();
    _resetNode.dispose();
    _exitNode.dispose();
    super.dispose();
  }

  InputDecoration _decoration(
    String label, {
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
              'Diagnostics Re-print',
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
              // Row 1: Invoice Search | Patient ID | Consult Doctor Name | PC (Reference)
              Row(
                children: [
                  Expanded(
                    child: SearchInputField(
                      controller: _invoiceSearchCtrl,
                      items: _invoiceSearchItems,
                      onSelect: _selectInvoice,
                      focusNode: _invoiceSearchNode,
                      decoration: _decoration(
                        'Invoice Search',
                        compact: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _pidCtrl,
                      readOnly: true,
                      decoration: _decoration(
                        'Patient ID',
                        compact: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _doctorCtrl,
                      readOnly: true,
                      decoration: _decoration(
                        'Consult Doctor Name',
                        compact: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _pcpCtrl,
                      readOnly: true,
                      decoration: _decoration(
                        'PC (Reference)',
                        compact: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              // Row 2: Patient Name | Age | DOB | Sex | Blood Group
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _nameCtrl,
                      readOnly: true,
                      decoration: _decoration('Patient Name'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 130,
                    child: TextField(
                      controller: _ageCtrl,
                      readOnly: true,
                      decoration: _decoration('Age'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 135,
                    child: TextField(
                      controller: _dobCtrl,
                      readOnly: true,
                      decoration: _decoration('DOB'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 110,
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
                      controller: _bloodCtrl,
                      readOnly: true,
                      decoration: _decoration('Blood Group'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              // Row 3: Contact | Address | Delivery Date | Com
              Row(
                children: [
                  SizedBox(
                    width: 160,
                    child: TextField(
                      controller: _contactCtrl,
                      readOnly: true,
                      decoration: _decoration('Contact'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _addressCtrl,
                      readOnly: true,
                      maxLines: 1,
                      decoration: _decoration('Address'),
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
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 200,
                    child: TextField(
                      controller: _comCtrl,
                      readOnly: true,
                      decoration: _decoration('Com', compact: true),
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

  List<(String, String, String, String, String)> get _invoiceSearchItems {
    return _invoiceRecords
        .map(
          (record) => (
            record['invoice'] ?? '',
            record['name'] ?? '',
            record['contact'] ?? '',
            record['address'] ?? '',
            record['dob'] ?? '',
          ),
        )
        .toList();
  }

  void _selectInvoice(int index) {
    if (index < 0 || index >= _invoiceRecords.length) return;
    final record = _invoiceRecords[index];
    setState(() {
      _invoiceSearchCtrl.text = record['invoice'] ?? '';
      _pidCtrl.text = record['pid'] ?? '';
      _nameCtrl.text = record['name'] ?? '';
      _doctorCtrl.text = record['doctor'] ?? '';
      _pcpCtrl.text = record['pcp'] ?? '';
      _contactCtrl.text = record['contact'] ?? '';
      _addressCtrl.text = record['address'] ?? '';
      _dobCtrl.text = record['dob'] ?? '';
      _sexCtrl.text = record['sex'] ?? '';
      _bloodCtrl.text = record['blood'] ?? '';
      _deliveryDateCtrl.text = record['delivery'] ?? '';
      _comCtrl.text = record['com'] ?? '';
      _ageCtrl.text = _ageFromDob(record['dob'] ?? '');
    });
    _printNode.requestFocus();
  }

  String _ageFromDob(String value) {
    try {
      final cleaned = value.replaceAll(',', '');
      final parts = cleaned.split(' ');
      if (parts.length != 3) return '';
      const months = {
        'Jan': 1,
        'Feb': 2,
        'Mar': 3,
        'Apr': 4,
        'May': 5,
        'Jun': 6,
        'Jul': 7,
        'Aug': 8,
        'Sep': 9,
        'Oct': 10,
        'Nov': 11,
        'Dec': 12,
      };
      final month = months[parts[0]];
      final day = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (month == null || day == null || year == null) return '';
      final dob = DateTime(year, month, day);
      final now = DateTime.now();
      var years = now.year - dob.year;
      if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
        years--;
      }
      if (years < 0) years = 0;
      return years.toString();
    } catch (_) {
      return '';
    }
  }

  Widget _serviceTable() {
    final total = _serviceRows.fold<double>(
      0,
      (sum, row) => sum + _toNum(row['price']),
    );
    final less = _toNum(_summaryLessCtrl.text);
    final payable = total - less;
    final paid = _toNum(_summaryLessCtrl.text);
    final due = payable - paid;
    const tableViewportHeight = 340.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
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
                                      final row = entry.value;
                                      return TableRow(
                                        children: [
                                          _ServiceDataCell(row['id'] ?? ''),
                                          _ServiceDataCell(
                                            row['service'] ?? '',
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          _ServiceDataCell(
                                            row['charge'] ?? '',
                                            textAlign: TextAlign.right,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          _ServiceDataCell(
                                            row['lessPercent'] ?? '',
                                            textAlign: TextAlign.right,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          _ServiceDataCell(
                                            row['less'] ?? '',
                                            textAlign: TextAlign.right,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          _ServiceDataCell(
                                            row['price'] ?? '',
                                            textAlign: TextAlign.right,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          const _ServiceDataCell(''),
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
                _summaryValueRow('Less', _numToText(less)),
                const SizedBox(height: 6),
                _summaryValueRow('Less %', _numToText(_toNum(_summaryLessPercentCtrl.text))),
                const SizedBox(height: 6),
                _summaryValueRow('Payable', _numToText(payable)),
                const SizedBox(height: 6),
                _summaryValueRow('Paid', _numToText(paid)),
                const SizedBox(height: 6),
                _summaryValueRow(
                  'Due',
                  _numToText(due < 0 ? 0.0 : due),
                  bold: true,
                  labelColor: Colors.red,
                  valueColor: Colors.red,
                  boxBgColor: Color(0xFFFFE3E3),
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

  Widget _summaryActionButtons() {
    final isPrintActive =
        _printNode.hasFocus || _hoveredSummaryActionIndex == 0;
    final isResetActive = _resetNode.hasFocus || _hoveredSummaryActionIndex == 1;
    final isExitActive = _exitNode.hasFocus || _hoveredSummaryActionIndex == 2;
    final hasAnyActive =
        isPrintActive || isResetActive || isExitActive;
    final printScale = !hasAnyActive || isPrintActive ? 1.0 : 0.92;
    final resetScale = !hasAnyActive || isResetActive ? 1.0 : 0.92;
    final exitScale = !hasAnyActive || isExitActive ? 1.0 : 0.92;

    return Column(
      children: [
        AnimatedScale(
          scale: printScale,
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
                  currentNode: _printNode,
                  onEnter: _onPrintAndContinue,
                ),
                child: ElevatedButton.icon(
                  focusNode: _printNode,
                  onPressed: _onPrintAndContinue,
                  icon: const Icon(Icons.print, size: 16),
                  label: const Text('Print & Continue'),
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
          scale: resetScale,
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
                  currentNode: _resetNode,
                  onEnter: _onReset,
                ),
                child: ElevatedButton.icon(
                  focusNode: _resetNode,
                  onPressed: _onReset,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Reset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE3A500),
                    foregroundColor: Colors.black87,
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
    final nodes = <FocusNode>[_printNode, _resetNode, _exitNode];
    final currentIndex = nodes.indexOf(currentNode);
    if (currentIndex == -1) return;

    final nextIndex = (currentIndex + delta).clamp(0, nodes.length - 1);
    nodes[nextIndex].requestFocus();
  }

  void _resetForm({bool showMessage = true}) {
    _invoiceSearchCtrl.clear();
    _pidCtrl.clear();
    _nameCtrl.clear();
    _ageCtrl.clear();
    _sexCtrl.clear();
    _contactCtrl.clear();
    _addressCtrl.clear();
    _bloodCtrl.clear();
    _dobCtrl.clear();
    _deliveryDateCtrl.clear();
    _pcpCtrl.clear();
    _doctorCtrl.clear();
    _comCtrl.clear();
    _summaryLessCtrl.text = '0';
    _summaryLessPercentCtrl.text = '0';
    if (showMessage) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Form reset')));
    }
    _invoiceSearchNode.requestFocus();
    setState(() {});
  }

  void _onPrintAndContinue() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Print & Continue queued')));
    _resetForm(showMessage: false);
  }

  void _onReset() {
    _resetForm(showMessage: true);
  }

  void _onExit() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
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

  double _toNum(String? value) {
    return double.tryParse((value ?? '').trim()) ?? 0;
  }

  String _numToText(double value) {
    return value.round().toString();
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
        bottom: const DiagnosticsTopNav(active: AppRoutes.diagnosticsReprint),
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


