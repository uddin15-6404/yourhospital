import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';
import './consultation_top_nav.dart';
import '../../widgets/patient_search_input_field.dart';
import '../../widgets/date_input_field.dart';

class ConsultationDueCollectionScreen extends StatefulWidget {
  const ConsultationDueCollectionScreen({super.key});

  @override
  State<ConsultationDueCollectionScreen> createState() =>
      _ConsultationDueCollectionScreenState();
}

class _ConsultationDueCollectionScreenState
    extends State<ConsultationDueCollectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pidCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  final _pcpCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  DateTime _dobDate = DateTime.now();
  final _ageYearCtrl = TextEditingController();
  final _ageMonthCtrl = TextEditingController();
  final _ageDayCtrl = TextEditingController();
  final _feeCtrl = TextEditingController(text: '500');
  final _paidCtrl = TextEditingController(text: '0');
  final _remarksCtrl = TextEditingController();
  final _collectionNode = FocusNode();
  String? _patientType = 'New';
  String? _sex;
  String? _blood = 'None / Not Available';
  bool _updatingFromDob = false;
  bool _updatingFromAge = false;

  final _patients = const [
    (
      'Ariyan Abbas',
      '017421842985',
      'P-260101-001',
      'Balco trad center',
      'Jan 01, 2026',
    ),
    (
      'Abbas Uddin Samir',
      '01742145845',
      'P-251118-262',
      'Balco trad center',
      'Nov 18, 2025',
    ),
    ('Khushi', 'N/A', 'P-251115-261', 'N/A', 'Nov 15, 2025'),
    ('Rubina', 'N/A', 'P-251115-260', 'N/A', 'Nov 15, 2025'),
  ];

  @override
  void dispose() {
    _pidCtrl.dispose();
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _doctorCtrl.dispose();
    _pcpCtrl.dispose();
    _dobCtrl.dispose();
    _feeCtrl.dispose();
    _paidCtrl.dispose();
    _remarksCtrl.dispose();
    _collectionNode.dispose();
    _ageYearCtrl.removeListener(_onAgeChanged);
    _ageMonthCtrl.removeListener(_onAgeChanged);
    _ageDayCtrl.removeListener(_onAgeChanged);
    _ageYearCtrl.dispose();
    _ageMonthCtrl.dispose();
    _ageDayCtrl.dispose();
    super.dispose();
  }

  double get _fee => double.tryParse(_feeCtrl.text) ?? 0;
  double get _paid => double.tryParse(_paidCtrl.text) ?? 0;
  double get _due => (_fee - _paid).clamp(0, double.infinity);

  @override
  void initState() {
    super.initState();
    _dobCtrl.text = _formatDate(_dobDate);
    _ageYearCtrl.addListener(_onAgeChanged);
    _ageMonthCtrl.addListener(_onAgeChanged);
    _ageDayCtrl.addListener(_onAgeChanged);
    _updateAgeFromDob();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Due collected')));
    }
  }

  void _reset() {
    _formKey.currentState?.reset();
    _pidCtrl.clear();
    _nameCtrl.clear();
    _contactCtrl.clear();
    _addressCtrl.clear();
    _doctorCtrl.clear();
    _pcpCtrl.clear();
    _dobDate = DateTime.now();
    _dobCtrl.text = _formatDate(_dobDate);
    _updateAgeFromDob();
    _remarksCtrl.clear();
    _feeCtrl.text = '500';
    _paidCtrl.text = '0';
    setState(() {
      _patientType = 'New';
      _sex = null;
      _blood = 'None / Not Available';
    });
  }

  void _selectPatient(int index) {
    final p = _patients[index];
    DateTime? parsedDob;
    try {
      final parts = p.$5.replaceAll(',', '').split(' ');
      if (parts.length == 3) {
        final month = _monthNames.indexWhere((m) => m == parts[0]);
        final day = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);
        if (month != -1 && day != null && year != null) {
          parsedDob = DateTime(year, month + 1, day);
        }
      }
    } catch (_) {}

    setState(() {
      _pidCtrl.text = p.$3;
      _nameCtrl.text = p.$1;
      _contactCtrl.text = p.$2 == 'N/A' ? '' : p.$2;
      _addressCtrl.text = p.$4 == 'N/A' ? '' : p.$4;
      if (parsedDob != null) {
        _dobDate = parsedDob;
        _dobCtrl.text = _formatDate(_dobDate);
      }
      _updateAgeFromDob();
      if (_collectionNode.canRequestFocus) {
        FocusScope.of(context).requestFocus(_collectionNode);
      }
    });
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}-${_monthNames[date.month - 1]}-${date.year}';

  void _updateAgeFromDob() {
    if (_updatingFromAge) return;
    _updatingFromDob = true;
    final today = DateTime.now();
    int years = today.year - _dobDate.year;
    if (today.month < _dobDate.month ||
        (today.month == _dobDate.month && today.day < _dobDate.day)) {
      years--;
    }
    final afterYears = DateTime(
      _dobDate.year + years,
      _dobDate.month,
      _dobDate.day,
    );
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
    _ageYearCtrl.text = years.toString();
    _ageMonthCtrl.text = months.toString();
    _ageDayCtrl.text = days.toString();
    _updatingFromDob = false;
  }

  void _onAgeChanged() {
    if (_updatingFromDob) return;
    _updatingFromAge = true;
    final today = DateTime.now();
    final years = int.tryParse(_ageYearCtrl.text) ?? 0;
    final months = int.tryParse(_ageMonthCtrl.text) ?? 0;
    final days = int.tryParse(_ageDayCtrl.text) ?? 0;
    DateTime dob = DateTime(today.year - years, today.month, today.day);
    dob = DateTime(dob.year, dob.month - months, dob.day);
    dob = dob.subtract(Duration(days: days));
    _dobDate = dob;
    _dobCtrl.text = _formatDate(dob);
    _updatingFromAge = false;
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = GoogleFonts.manrope(
      fontWeight: FontWeight.w700,
      color: Colors.black87,
      fontSize: 15,
    );

    InputDecoration decoration(String label, {Widget? suffix}) =>
        InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          labelStyle: TextStyle(
            color: Colors.blue.shade600,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          isDense: true,
          visualDensity: const VisualDensity(horizontal: -0.5, vertical: -0.5),
          filled: true,
          fillColor: const Color(0xFFF1F4F8),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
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
        );

    Widget field(String label, Widget child) => child;

    Widget formSection() => Container(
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.lightBlue.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: Color(0xFF0F6DDC),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Consultation Due Collection',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F6DDC),
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  field(
                    'Patient ID',
                    PatientSearchInputField(
                      controller: _pidCtrl,
                      decoration: decoration(
                        'Search by name, phone, or ID',
                        suffix: const Icon(Icons.search),
                      ),
                      patients: _patients,
                      onSelect: (index) => _selectPatient(index),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: decoration('Full name'),
                    readOnly: true,
                    enabled: false,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressCtrl,
                    maxLines: 2,
                    decoration: decoration('Present Address'),
                    readOnly: true,
                    enabled: false,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _contactCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: decoration('Contact No'),
                          readOnly: true,
                          enabled: false,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: DateInputField(
                          label: 'DOB',
                          controller: _dobCtrl,
                          initialDate: _dobDate,
                          firstDate: DateTime(1900),
                          lastDate: DateTime(DateTime.now().year + 2),
                          enabled: false,
                          onChanged: (d) {
                            setState(() => _dobDate = d);
                            _updateAgeFromDob();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Text('Age *', style: labelStyle),
                            ),
                            SizedBox(
                              width: 64,
                              child: TextFormField(
                                controller: _ageYearCtrl,
                                decoration: decoration('Y'),
                                readOnly: true,
                                enabled: false,
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 64,
                              child: TextFormField(
                                controller: _ageMonthCtrl,
                                decoration: decoration('M'),
                                readOnly: true,
                                enabled: false,
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 64,
                              child: TextFormField(
                                controller: _ageDayCtrl,
                                decoration: decoration('D'),
                                readOnly: true,
                                enabled: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          initialValue: _sex,
                          decoration: decoration('Sex'),
                          items: const ['Male', 'Female', 'Other']
                              .map(
                                (s) =>
                                    DropdownMenuItem(value: s, child: Text(s)),
                              )
                              .toList(),
                          onChanged: null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 760;
                      if (isWide) {
                        return Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _blood,
                                decoration: decoration('Blood Group'),
                                items:
                                    const [
                                          'None / Not Available',
                                          'A+ (Positive)',
                                          'A- (Negative)',
                                          'B+ (Positive)',
                                          'B- (Negative)',
                                          'AB+ (Positive)',
                                          'AB- (Negative)',
                                          'O+ (Positive)',
                                          'O- (Negative)',
                                        ]
                                        .map(
                                          (b) => DropdownMenuItem(
                                            value: b,
                                            child: Text(b),
                                          ),
                                        )
                                        .toList(),
                                onChanged: null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _patientType,
                                decoration: decoration('Patient Type'),
                                items: const ['New', 'Returning']
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _doctorCtrl,
                                decoration: decoration('DR Code/Name'),
                                readOnly: true,
                                enabled: false,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _pcpCtrl,
                                decoration: decoration('PC Code/Name'),
                                readOnly: true,
                                enabled: false,
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _blood,
                                  decoration: decoration('Blood Group'),
                                  items:
                                      const [
                                            'None / Not Available',
                                            'A+ (Positive)',
                                            'A- (Negative)',
                                            'B+ (Positive)',
                                            'B- (Negative)',
                                            'AB+ (Positive)',
                                            'AB- (Negative)',
                                            'O+ (Positive)',
                                            'O- (Negative)',
                                          ]
                                          .map(
                                            (b) => DropdownMenuItem(
                                              value: b,
                                              child: Text(b),
                                            ),
                                          )
                                          .toList(),
                                  onChanged: null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _patientType,
                                  decoration: decoration('Patient Type'),
                                  items: const ['New', 'Returning']
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(e),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _doctorCtrl,
                                  decoration: decoration('DR Code/Name'),
                                  readOnly: true,
                                  enabled: false,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _pcpCtrl,
                                  decoration: decoration('PC Code/Name'),
                                  readOnly: true,
                                  enabled: false,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    Widget sideColumn() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaymentSummary(
          feeCtrl: _feeCtrl,
          paidCtrl: _paidCtrl,
          remarksCtrl: _remarksCtrl,
          due: _due,
          onChanged: () => setState(() {}),
          onSubmit: _submit,
          collectionNode: _collectionNode,
        ),
        _actionButton(
          label: 'Save & Print',
          icon: Icons.print_outlined,
          color: const Color(0xFF3B82F6),
          onPressed: _submit,
        ),
        const SizedBox(height: 10),
        _actionButton(
          label: 'Save & Continue',
          icon: Icons.save_alt_outlined,
          color: const Color(0xFF59A174),
          onPressed: _submit,
        ),
        const SizedBox(height: 10),
        _actionButton(
          label: 'Reset Form',
          icon: Icons.refresh,
          color: const Color(0xFFE3A500),
          foreground: Colors.black87,
          onPressed: _reset,
        ),
        const SizedBox(height: 10),
        _actionButton(
          label: 'Exit',
          icon: Icons.close,
          color: const Color(0xFF5D6571),
          onPressed: () =>
              Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: const ConsultationTopNav(active: AppRoutes.consultationDue),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth.clamp(0.0, 980.0);
            final isWide = maxWidth >= 900;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: formSection()),
                            const SizedBox(width: 16),
                            SizedBox(width: 320, child: sideColumn()),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            formSection(),
                            const SizedBox(height: 16),
                            sideColumn(),
                            const SizedBox(height: 12),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    Color? foreground,
    bool dimmed = false,
    VoidCallback? onPressed,
  }) {
    final bg = dimmed || onPressed == null ? color.withValues(alpha: 0.35) : color;
    final fg = dimmed ? Colors.grey.shade700 : foreground ?? Colors.white;
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(
        label,
        style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
      ),
    );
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
}

class _PaymentSummary extends StatelessWidget {
  const _PaymentSummary({
    required this.feeCtrl,
    required this.paidCtrl,
    required this.remarksCtrl,
    required this.due,
    required this.onChanged,
    required this.onSubmit,
    required this.collectionNode,
  });

  final TextEditingController feeCtrl;
  final TextEditingController paidCtrl;
  final TextEditingController remarksCtrl;
  final double due;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;
  final FocusNode collectionNode;

  @override
  Widget build(BuildContext context) {
    InputDecoration decoration(String hint) => InputDecoration(
      labelText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      labelStyle: TextStyle(
        color: Colors.blue.shade600,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      isDense: true,
      visualDensity: const VisualDensity(horizontal: -0.5, vertical: -0.5),
      filled: true,
      fillColor: const Color(0xFFF1F4F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 8,
      shadowColor: Colors.black12,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F6DDC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Text(
                  'Payment Summary',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F6DDC),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _row('Due Amount', feeCtrl, decoration, onChanged, readOnly: true),
            const SizedBox(height: 10),
            _row(
              'Collection Amount',
              paidCtrl,
              decoration,
              onChanged,
              focusNode: collectionNode,
              action: TextInputAction.done,
              onSubmit: onSubmit,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4F4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Text(
                    'Remaining Due',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w800,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    due.toStringAsFixed(0),
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Remarks:',
              style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: remarksCtrl,
              decoration: decoration('Any additional notes...'),
              maxLines: null,
              readOnly: true,
              enabled: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    String label,
    TextEditingController ctrl,
    InputDecoration Function(String) deco,
    VoidCallback onChanged, {
    bool allowMultiline = false,
    bool readOnly = false,
    FocusNode? focusNode,
    TextInputAction action = TextInputAction.done,
    VoidCallback? onSubmit,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 140,
          child: TextFormField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            onChanged: (_) => onChanged(),
            decoration: deco('0'),
            textAlign: TextAlign.right,
            readOnly: readOnly,
            enabled: !readOnly,
            focusNode: focusNode,
            textInputAction: action,
            onFieldSubmitted: (_) => onSubmit?.call(),
            maxLines: allowMultiline ? null : 1,
          ),
        ),
      ],
    );
  }
}



