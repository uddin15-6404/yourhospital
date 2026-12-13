import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../db/database.dart';
import '../../routes/routes.dart';
import '../../services/patient_api.dart';
import './patient_top_nav.dart';
import '../../widgets/date_input_field.dart';
import '../../widgets/age_input_row.dart';
import '../../widgets/patient_search_input_field.dart';
import '../../widgets/server_notification_popup.dart';

class EditInvoiceScreen extends StatefulWidget {
  const EditInvoiceScreen({super.key});

  @override
  State<EditInvoiceScreen> createState() => _EditInvoiceScreenState();
}

class _EditInvoiceScreenState extends State<EditInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _ageYearCtrl = TextEditingController();
  final _ageMonthCtrl = TextEditingController();
  final _ageDayCtrl = TextEditingController();
  final _regFeesCtrl = TextEditingController();
  final _regDateCtrl = TextEditingController();
  final _regDateNode = FocusNode();
  final _searchNode = FocusNode();
  final _nameNode = FocusNode();
  final _addressNode = FocusNode();
  final _contactNode = FocusNode();
  final _dobNode = FocusNode();
  final _ageYearNode = FocusNode();
  final _ageMonthNode = FocusNode();
  final _ageDayNode = FocusNode();
  final _sexNode = FocusNode();
  final _bloodNode = FocusNode();
  final _regFeesNode = FocusNode();
  DateTime _regDate = DateTime.now();
  DateTime _dobDate = DateTime.now();
  String? _sex;
  String? _blood;
  int? _selectedIndex;
  String? _initialPatientId;
  bool _updatingFromDob = false;
  bool _updatingFromAge = false;
  bool _loadingPatients = true;

  List<(String, String, String, String, String)> _patients = [];

  @override
  void initState() {
    super.initState();
    _ageYearCtrl.addListener(_onAgeChanged);
    _ageMonthCtrl.addListener(_onAgeChanged);
    _ageDayCtrl.addListener(_onAgeChanged);
    _dobCtrl.text = _formatDate(_dobDate);
    _updateAgeFromDob();
    _initPatients();
  }

  Future<void> _initPatients() async {
    await DatabaseHelper.instance.open();
    await DatabaseHelper.instance.seedPatientsIfEmpty();
    await _loadPatients();
  }

  Future<void> _loadPatients() async {
    final loaded = await DatabaseHelper.instance.getPatientTuples();
    if (!mounted) return;
    setState(() {
      _patients = loaded
          .map((p) => (p.$1, p.$2, p.$3, p.$4, _formatDateForSearch(p.$5)))
          .toList();
      _loadingPatients = false;
    });
  }

  @override
  void dispose() {
    _ageYearCtrl.removeListener(_onAgeChanged);
    _ageMonthCtrl.removeListener(_onAgeChanged);
    _ageDayCtrl.removeListener(_onAgeChanged);
    _searchCtrl.dispose();
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _contactCtrl.dispose();
    _dobCtrl.dispose();
    _ageYearCtrl.dispose();
    _ageMonthCtrl.dispose();
    _ageDayCtrl.dispose();
    _regFeesCtrl.dispose();
    _regDateCtrl.dispose();
    _regDateNode.dispose();
    _searchNode.dispose();
    _nameNode.dispose();
    _addressNode.dispose();
    _contactNode.dispose();
    _dobNode.dispose();
    _ageYearNode.dispose();
    _ageMonthNode.dispose();
    _ageDayNode.dispose();
    _sexNode.dispose();
    _bloodNode.dispose();
    _regFeesNode.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}-${_monthNames[date.month - 1]}-${date.year}';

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

  Future<void> _selectPatient(int index) async {
    final patient = _patients[index];
    final details = await DatabaseHelper.instance.getPatientByPatientId(patient.$3);
    if (!mounted) return;
    setState(() {
      _selectedIndex = index;
      _nameCtrl.text = patient.$1;
      _contactCtrl.text = patient.$2 == 'N/A' ? '' : patient.$2;
      _addressCtrl.text = patient.$4 == 'N/A' ? '' : patient.$4;
      _searchCtrl.text = patient.$3;

      final gender = details?['gender'] as String?;
      _sex = (gender == null || gender.trim().isEmpty) ? null : gender;

      final blood = details?['blood_group'] as String?;
      _blood = (blood == null || blood.trim().isEmpty) ? null : blood;

      final dobRaw = details?['dob'] as String?;
      final parsedDob = dobRaw == null ? null : DateTime.tryParse(dobRaw);
      if (parsedDob != null) {
        _dobDate = parsedDob;
        _dobCtrl.text = _formatDate(parsedDob);
        _updateAgeFromDob();
      }
    });
  }

  void _reset() {
    _formKey.currentState?.reset();
    _searchCtrl.clear();
    _regDate = DateTime.now();
    _dobDate = DateTime.now();
    _regDateCtrl.text = _formatDate(_regDate);
    _dobCtrl.text = _formatDate(_dobDate);
    _nameCtrl.clear();
    _addressCtrl.clear();
    _contactCtrl.clear();
    _ageYearCtrl.clear();
    _ageMonthCtrl.clear();
    _ageDayCtrl.clear();
    _regFeesCtrl.clear();
    setState(() {
      _sex = null;
      _blood = null;
      _selectedIndex = null;
    });
    _updateAgeFromDob();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _savePatient();
  }

  Future<void> _savePatient() async {
    final patientId = _searchCtrl.text.trim().isEmpty
        ? _generatePatientId()
        : _searchCtrl.text.trim();

    try {
      // Save directly to server first
      final payload = <String, dynamic>{
        'patient_id': patientId,
        'reg_date': _regDate.toIso8601String(),
        'name': _nameCtrl.text.trim(),
        'address': _addressCtrl.text.trim().isEmpty
            ? null
            : _addressCtrl.text.trim(),
        'phone': _contactCtrl.text.trim().isEmpty
            ? null
            : _contactCtrl.text.trim(),
        'dob': _dobDate.toIso8601String(),
        'gender': _sex,
        'blood_group': _blood,
        'reg_fee': int.tryParse(_regFeesCtrl.text.trim()),
        // Add default patient type if needed, or get from UI if you add a field later
        'patient_type': 'General',
      };

      await PatientApi().upsertPatient(payload);

      // Removed immediate local save as per request.
      // Local database will be updated via background sync from server logs.

      _searchCtrl.text = patientId;
      await _loadPatients();

      if (!mounted) return;
      ServerNotificationPopup.show(
        context,
        title: 'Success',
        message: 'Patient updated to server\nID: $patientId',
        isError: false,
      );
    } catch (e) {
      if (!mounted) return;
      ServerNotificationPopup.show(
        context,
        title: 'Error',
        message: 'Could not update to server: $e',
        isError: true,
      );
    }
  }

  String _generatePatientId() {
    final now = DateTime.now();
    final yy = (now.year % 100).toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    final serial = (now.millisecond % 1000).toString().padLeft(3, '0');
    return 'P-$yy$mm$dd-$serial';
  }

  String _formatDateForSearch(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return '${_monthNames[parsed.month - 1]} ${parsed.day.toString().padLeft(2, '0')}, ${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    _initialPatientId ??= ModalRoute.of(context)?.settings.arguments as String?;
    if (_initialPatientId != null && _selectedIndex == null) {
      final idx = _patients.indexWhere((p) => p.$3 == _initialPatientId);
      if (idx != -1) {
        _selectPatient(idx);
      }
      _initialPatientId = null; // only process once
    }

    _regDateCtrl.text = _formatDate(_regDate);
    if (_dobCtrl.text.isEmpty) {
      _dobCtrl.text = _formatDate(_dobDate);
    }
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(64),
          child: PatientTopNav(active: AppRoutes.editInvoice),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth.clamp(0.0, 980.0);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Container(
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
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                          Icons.manage_accounts,
                                          color: Color(0xFF0F6DDC),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Edit Patient Information',
                                        style: GoogleFonts.montserrat(
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF0F6DDC),
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                if (_loadingPatients)
                                  const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                else
                                  _buildForm(maxWidth: maxWidth),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _actionButton(
                            label: 'Update',
                            icon: Icons.save_alt_outlined,
                            color: const Color(0xFF59A174),
                            dimmed: _selectedIndex == null,
                            onPressed: () {
                              if (_selectedIndex == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please select a patient first',
                                    ),
                                  ),
                                );
                                return;
                              }
                              _submit();
                            },
                          ),
                          const SizedBox(height: 12),
                          _actionButton(
                            label: 'Reset Form',
                            icon: Icons.refresh,
                            color: const Color(0xFFE3A500),
                            foreground: Colors.black87,
                            onPressed: _reset,
                          ),
                          const SizedBox(height: 12),
                          _actionButton(
                            label: 'Exit',
                            icon: Icons.close,
                            color: const Color(0xFF5D6571),
                            onPressed: () => Navigator.of(
                              context,
                            ).pushReplacementNamed(AppRoutes.dashboard),
                          ),
                        ],
                      ),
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

  Widget _buildForm({required double maxWidth}) {
    final labelStyle = GoogleFonts.manrope(
      fontWeight: FontWeight.w700,
      color: Colors.black87,
      fontSize: 15,
    );

    InputDecoration decoration(String label, {Widget? suffixIcon}) =>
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
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF2F6FED), width: 1.3),
          ),
          suffixIcon: suffixIcon,
        );

    Widget singleField({
      required String label,
      bool required = false,
      TextEditingController? controller,
      String? hint,
      TextInputType? keyboard,
      FormFieldValidator<String>? validator,
      Widget? suffixIcon,
      bool readOnly = false,
      VoidCallback? onTap,
      double? width,
      List<TextInputFormatter>? inputFormatters,
    }) {
      return SizedBox(
        width: width ?? maxWidth,
        child: TextFormField(
          controller: controller,
          focusNode: switch (label) {
            'Reg.' => _regDateNode,
            'Name' => _nameNode,
            'Address' => _addressNode,
            'Contact' => _contactNode,
            'DOB' => _dobNode,
            'Reg. Fees' => _regFeesNode,
            _ => null,
          },
          textInputAction: TextInputAction.next,
          keyboardType: keyboard,
          validator: required
              ? validator ??
                    (v) => v == null || v.trim().isEmpty
                        ? '$label is required'
                        : null
              : validator,
          readOnly: readOnly,
          onTap: onTap,
          onFieldSubmitted: (_) {
            switch (label) {
              case 'Reg.':
                FocusScope.of(context).requestFocus(_nameNode);
                break;
              case 'Name':
                FocusScope.of(context).requestFocus(_addressNode);
                break;
              case 'Address':
                FocusScope.of(context).requestFocus(_contactNode);
                break;
              case 'Contact':
                FocusScope.of(context).requestFocus(_dobNode);
                break;
              case 'DOB':
                FocusScope.of(context).requestFocus(_ageYearNode);
                break;
              case 'Reg. Fees':
                _submit();
                break;
            }
          },
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          decoration: decoration(hint ?? label, suffixIcon: suffixIcon),
        ),
      );
    }

    Widget dropdownField({
      required String label,
      required List<String> options,
      required String? value,
      bool required = false,
      required void Function(String?) onChanged,
      double? width,
    }) {
      return SizedBox(
        width: width ?? maxWidth,
        child: SizedBox(
          height: 46,
          child: DropdownButtonFormField<String>(
            isDense: true,
            isExpanded: true,
            iconSize: 18,
            initialValue: value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            items: options
                .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                .toList(),
            decoration: decoration(label).copyWith(
              labelText: null,
              hintText: label,
              floatingLabelBehavior: FloatingLabelBehavior.never,
              isCollapsed: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              constraints: const BoxConstraints.tightFor(height: 46),
            ),
            focusNode: label == 'Sex' ? _sexNode : _bloodNode,
            onChanged: (v) {
              onChanged(v);
              if (label == 'Sex') {
                FocusScope.of(context).requestFocus(_bloodNode);
              } else if (label == 'Blood') {
                FocusScope.of(context).requestFocus(_regFeesNode);
              }
            },
            validator: required
                ? (v) => v == null || v.isEmpty
                      ? 'Select $label'.toLowerCase()
                      : null
                : null,
          ),
        ),
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: SearchInputField(
                  controller: _searchCtrl,
                  focusNode: _searchNode,
                  items: _patients,
                  onSelect: _selectPatient,
                  nextFocusOnEmpty: _regDateNode,
                  decoration: decoration(
                    'Search by name, phone, or ID',
                    suffixIcon: GestureDetector(
                      onTap: () => SearchInputField.openSearchDialog(
                        context: context,
                        controller: _searchCtrl,
                        items: _patients,
                        onSelect: _selectPatient,
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(Icons.search, size: 20),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: DateInputField(
                  label: 'Reg.',
                  controller: _regDateCtrl,
                  initialDate: _regDate,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(DateTime.now().year + 2),
                  focusNode: _regDateNode,
                  nextFocus: _nameNode,
                  onChanged: (d) => setState(() => _regDate = d),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          singleField(
            label: 'Name',
            required: true,
            controller: _nameCtrl,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Name is required' : null,
          ),
          const SizedBox(height: 10),
          singleField(
            label: 'Address',
            controller: _addressCtrl,
            hint: 'Present Address',
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: singleField(
                  label: 'Contact',
                  required: true,
                  controller: _contactCtrl,
                  keyboard: TextInputType.phone,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Contact is required'
                      : null,
                  hint: 'Contact No',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DateInputField(
                  label: 'DOB',
                  controller: _dobCtrl,
                  initialDate: _dobDate,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(DateTime.now().year + 2),
                  focusNode: _dobNode,
                  nextFocus: _ageYearNode,
                  onChanged: (d) {
                    setState(() => _dobDate = d);
                    _updateAgeFromDob();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: AgeInputRow(
                  yearCtrl: _ageYearCtrl,
                  monthCtrl: _ageMonthCtrl,
                  dayCtrl: _ageDayCtrl,
                  yearNode: _ageYearNode,
                  monthNode: _ageMonthNode,
                  dayNode: _ageDayNode,
                  nextFocus: _sexNode,
                  decoration: (label) => decoration(label),
                  onChanged: _onAgeChanged,
                  labelStyle: labelStyle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: dropdownField(
                  label: 'Sex',
                  required: true,
                  value: _sex,
                  options: const ['Male', 'Female', 'Other'],
                  onChanged: (v) => setState(() => _sex = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: dropdownField(
                  label: 'Blood',
                  value: _blood,
                  options: const [
                    'Not Available',
                    'A+ (Positive)',
                    'A- (Negative)',
                    'B+ (Positive)',
                    'B- (Negative)',
                    'AB+ (Positive)',
                    'AB- (Negative)',
                    'O+ (Positive)',
                    'O- (Negative)',
                  ],
                  onChanged: (v) => setState(() => _blood = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: singleField(
                  label: 'Reg. Fees',
                  controller: _regFeesCtrl,
                  keyboard: TextInputType.number,
                  hint: 'Reg. Fees',
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ],
          ),
        ],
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
    final bg = dimmed || onPressed == null
        ? color.withValues(alpha: 0.35)
        : color;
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
