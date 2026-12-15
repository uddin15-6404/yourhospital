import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
import '../../widgets/age_input_row.dart';
import '../../widgets/date_input_field.dart';
import '../../widgets/doctor_search_input_field.dart';
import '../../widgets/patient_search_input_field.dart';
import '../../widgets/pc_search_input_field.dart';
import 'hospital_bed_picker.dart';
import 'hospital_sample_beds.dart';
import 'hospital_top_nav.dart';

class HospitalAdmissionScreen extends StatefulWidget {
  const HospitalAdmissionScreen({super.key});

  @override
  State<HospitalAdmissionScreen> createState() =>
      _HospitalAdmissionScreenState();
}

class _HospitalAdmissionScreenState extends State<HospitalAdmissionScreen> {
  static const double _admissionFee = 300;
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

  // Sample data for design work, same shape as the diagnostic invoice.
  final _patients = const [
    (
      'Ariyan Abbas',
      '01742184298',
      'P-260101-001',
      'Balco Trade Center',
      'Jan 01, 1996',
    ),
    (
      'Abbas Uddin Samir',
      '01742145845',
      'P-251118-262',
      'Balco Trade Center',
      'Nov 18, 1988',
    ),
    ('Khushi', 'N/A', 'P-251115-261', 'N/A', 'Nov 15, 2015'),
    ('Rubina', 'N/A', 'P-251115-260', 'N/A', 'Nov 15, 1979'),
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

  final _pidCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageYCtrl = TextEditingController();
  final _ageMCtrl = TextEditingController();
  final _ageDCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _admitDateCtrl = TextEditingController();
  final _pcpCtrl = TextEditingController();
  final _admitDoctorCtrl = TextEditingController();
  final _consultantDoctorCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _guardianCtrl = TextEditingController();
  final _relationCtrl = TextEditingController();
  final _payCtrl = TextEditingController();

  final _patientSearchNode = FocusNode();
  final _nameNode = FocusNode();
  final _ageYNode = FocusNode();
  final _ageMNode = FocusNode();
  final _ageDNode = FocusNode();
  final _dobNode = FocusNode();

  String? _sex;
  String? _blood;
  HospitalBed? _bed;
  DateTime _dobDate = DateTime.now();
  DateTime _admitDate = DateTime.now();
  final List<(String, String)> _extraGuardians = [];

  @override
  void dispose() {
    for (final c in [
      _pidCtrl,
      _nameCtrl,
      _ageYCtrl,
      _ageMCtrl,
      _ageDCtrl,
      _contactCtrl,
      _addressCtrl,
      _dobCtrl,
      _admitDateCtrl,
      _pcpCtrl,
      _admitDoctorCtrl,
      _consultantDoctorCtrl,
      _remarksCtrl,
      _guardianCtrl,
      _relationCtrl,
      _payCtrl,
    ]) {
      c.dispose();
    }
    for (final n in [
      _patientSearchNode,
      _nameNode,
      _ageYNode,
      _ageMNode,
      _ageDNode,
      _dobNode,
    ]) {
      n.dispose();
    }
    super.dispose();
  }

  // ---- Calculations -------------------------------------------------------

  double get _total => _admissionFee + (_bed?.charge ?? 0);
  double get _paid => (double.tryParse(_payCtrl.text) ?? 0).clamp(0, _total);
  double get _due => _total - _paid;

  DateTime? _parseDob(String text) {
    final parts = text.replaceAll(',', '').split(' ');
    if (parts.length != 3) return null;
    final month = _monthNames.indexOf(parts[0]);
    final day = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (month == -1 || day == null || year == null) return null;
    return DateTime(year, month + 1, day);
  }

  void _updateAgeFromDob(DateTime dob) {
    final today = DateTime.now();
    var years = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      years--;
    }
    final afterYears = DateTime(dob.year + years, dob.month, dob.day);
    var months = today.month - afterYears.month;
    if (today.day < afterYears.day) months--;
    if (months < 0) months += 12;
    final afterMonths = DateTime(
      afterYears.year,
      afterYears.month + months,
      afterYears.day,
    );
    _ageYCtrl.text = '$years';
    _ageMCtrl.text = '$months';
    _ageDCtrl.text = '${today.difference(afterMonths).inDays}';
  }

  void _onAgeChanged() {
    final years = int.tryParse(_ageYCtrl.text) ?? 0;
    final months = int.tryParse(_ageMCtrl.text) ?? 0;
    final days = int.tryParse(_ageDCtrl.text) ?? 0;
    final today = DateTime.now();
    setState(() {
      _dobDate = DateTime(
        today.year - years,
        today.month - months,
        today.day - days,
      );
    });
  }

  void _selectPatient(int index) {
    final p = _patients[index];
    final dob = _parseDob(p.$5);
    setState(() {
      _pidCtrl.text = p.$3;
      _nameCtrl.text = p.$1;
      _contactCtrl.text = p.$2 == 'N/A' ? '' : p.$2;
      _addressCtrl.text = p.$4 == 'N/A' ? '' : p.$4;
      if (dob != null) {
        _dobDate = dob;
        _updateAgeFromDob(dob);
      }
    });
  }

  // ---- Actions ------------------------------------------------------------

  List<String> _missingFields() {
    final age = [_ageYCtrl, _ageMCtrl, _ageDCtrl];
    return [
      if (_nameCtrl.text.trim().isEmpty) 'Name',
      if (age.every((c) => (int.tryParse(c.text) ?? 0) == 0)) 'Age',
      if (_sex == null) 'Sex',
      if (_contactCtrl.text.length != 11) 'Phone (11 digits)',
      if (_bed == null) 'Bed',
      if (_guardianCtrl.text.trim().isEmpty) 'Guardian',
    ];
  }

  void _showMessage(String text, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  void _save() {
    final missing = _missingFields();
    if (missing.isNotEmpty) {
      _showMessage('Please fill: ${missing.join(', ')}', Colors.red.shade700);
      return;
    }
    // TODO: send to the backend once the admission API is available.
    _showMessage(
      'Form is complete. Design preview only, nothing was saved.',
      AppColors.success,
    );
  }

  void _reset() =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.hospitalAdmission);

  Future<void> _addGuardian() async {
    var name = '';
    var relation = '';
    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Guardian'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Guardian Name'),
                onChanged: (v) => name = v.trim(),
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: const InputDecoration(labelText: 'Relation'),
                onChanged: (v) => relation = v.trim(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (added == true && name.isNotEmpty && mounted) {
      setState(() => _extraGuardians.add((name, relation)));
    }
  }

  // ---- UI -----------------------------------------------------------------

  InputDecoration _decoration(String label, {Widget? suffix}) =>
      InputDecoration(labelText: label, isDense: true, suffixIcon: suffix);

  Widget _fieldRow(List<Widget> fields) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: fields[i]),
        ],
      ],
    ),
  );

  Widget _text(
    String label,
    TextEditingController controller, {
    FocusNode? focusNode,
    int lines = 1,
    List<TextInputFormatter>? formatters,
  }) => TextField(
    controller: controller,
    focusNode: focusNode,
    maxLines: lines,
    inputFormatters: formatters,
    textInputAction: TextInputAction.next,
    decoration: _decoration(label),
  );

  Widget _dropdown(
    String label,
    List<String> options,
    String? value,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String>(
    initialValue: value,
    isExpanded: true,
    decoration: _decoration(label),
    items: [
      for (final option in options)
        DropdownMenuItem(value: option, child: Text(option)),
    ],
    onChanged: onChanged,
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 10),
    child: Text(
      text,
      style: GoogleFonts.montserrat(
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
      ),
    ),
  );

  Widget _formCard() {
    const search = Icon(Icons.search, size: 20);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading('Patient Details'),
            _fieldRow([
              PatientSearchInputField(
                controller: _pidCtrl,
                focusNode: _patientSearchNode,
                autofocus: true,
                nextFocusOnEmpty: _nameNode,
                decoration: _decoration('Patient Search', suffix: search),
                patients: _patients,
                onSelect: _selectPatient,
              ),
              _text('Patient Name *', _nameCtrl, focusNode: _nameNode),
            ]),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 310,
                    child: AgeInputRow(
                      yearCtrl: _ageYCtrl,
                      monthCtrl: _ageMCtrl,
                      dayCtrl: _ageDCtrl,
                      yearNode: _ageYNode,
                      monthNode: _ageMNode,
                      dayNode: _ageDNode,
                      decoration: _decoration,
                      onChanged: _onAgeChanged,
                      nextFocus: _dobNode,
                      labelText: 'Age *',
                      labelStyle: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DateInputField(
                      label: 'DOB',
                      controller: _dobCtrl,
                      focusNode: _dobNode,
                      initialDate: _dobDate,
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                      onChanged: (d) => setState(() {
                        _dobDate = d;
                        _updateAgeFromDob(d);
                      }),
                    ),
                  ),
                ],
              ),
            ),
            _fieldRow([
              _dropdown(
                'Sex *',
                _sexOptions,
                _sex,
                (v) => setState(() => _sex = v),
              ),
              _dropdown(
                'Blood Group',
                _bloodOptions,
                _blood,
                (v) => setState(() => _blood = v),
              ),
              _text(
                'Phone *',
                _contactCtrl,
                formatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
              ),
            ]),
            _fieldRow([_text('Address', _addressCtrl)]),
            _heading('Admission'),
            _fieldRow([
              DateInputField(
                label: 'Admission Date',
                controller: _admitDateCtrl,
                initialDate: _admitDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                onChanged: (d) => setState(() => _admitDate = d),
              ),
              PcSearchInputField(
                controller: _pcpCtrl,
                decoration: _decoration('PC Search', suffix: search),
                pcs: _pcs,
                onSelect: (i) => setState(
                  () => _pcpCtrl.text = '${_pcs[i].$3} (${_pcs[i].$1})',
                ),
              ),
            ]),
            _fieldRow([
              DoctorSearchInputField(
                controller: _admitDoctorCtrl,
                decoration: _decoration('Admit Doctor', suffix: search),
                doctors: _doctors,
                onSelect: (i) => setState(
                  () => _admitDoctorCtrl.text =
                      '${_doctors[i].$3} (${_doctors[i].$1})',
                ),
              ),
              DoctorSearchInputField(
                controller: _consultantDoctorCtrl,
                decoration: _decoration('Consultant Doctor', suffix: search),
                doctors: _doctors,
                onSelect: (i) => setState(
                  () => _consultantDoctorCtrl.text =
                      '${_doctors[i].$3} (${_doctors[i].$1})',
                ),
              ),
            ]),
            _fieldRow([_text('Remarks', _remarksCtrl, lines: 2)]),
            _heading('Guardian'),
            _fieldRow([
              _text('Guardian C/O *', _guardianCtrl),
              _text('Relation', _relationCtrl),
            ]),
            for (var i = 0; i < _extraGuardians.length; i++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(_extraGuardians[i].$1),
                subtitle: Text(_extraGuardians[i].$2),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove guardian',
                  onPressed: () => setState(() => _extraGuardians.removeAt(i)),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _addGuardian,
                icon: const Icon(Icons.add),
                label: const Text('Add Guardian'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bedCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading('Available Beds *'),
            HospitalBedPicker(
              selected: _bed,
              onChanged: (bed) => setState(() => _bed = bed),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, double value, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          '${value.toStringAsFixed(0)}',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w800,
            color: color ?? AppColors.dark,
          ),
        ),
      ],
    ),
  );

  Widget _paymentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading('Payment Summary'),
            _summaryRow('Admission Fee', _admissionFee),
            _summaryRow(
              _bed == null ? 'Bed Charge' : 'Bed Charge (${_bed!.number})',
              _bed?.charge ?? 0,
            ),
            const Divider(),
            _summaryRow('Total', _total),
            _summaryRow('Paid', _paid, color: Colors.green),
            _summaryRow('Due', _due, color: Colors.red),
            const SizedBox(height: 10),
            TextField(
              controller: _payCtrl,
              textAlign: TextAlign.right,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _decoration('Pay Now'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
              ),
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Save Admission'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.close),
              label: const Text('Clear Form'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: const HospitalTopNav(active: AppRoutes.hospitalAdmission),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final side = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _bedCard(),
                      const SizedBox(height: 12),
                      _paymentCard(),
                    ],
                  );
                  if (constraints.maxWidth < 900) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [_formCard(), const SizedBox(height: 12), side],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _formCard()),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: side),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
