import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../db/database.dart';
import '../../models/patient.dart';
import '../../routes/routes.dart';
import './patient_top_nav.dart';

const _text = Color(0xFF0B2A33);
const _muted = Color(0xFF5C6B73);
const _accent = Color(0xFF12C29E);
const _info = Color(0xFF0B6FA4);

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  List<Patient> _patients = [];

  String _query = '';
  bool _showArchived = false;
  bool _loading = true;
  final FocusNode _searchNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  @override
  void dispose() {
    _searchNode.dispose();
    super.dispose();
  }

  Future<void> _loadPatients() async {
    final rows = await DatabaseHelper.instance.getPatientsForList();
    if (!mounted) return;
    setState(() {
      _patients = rows.map(_mapPatient).toList();
      _loading = false;
    });
  }

  Patient _mapPatient(Map<String, Object?> row) {
    final id = (row['patient_id'] as String?) ?? '';
    final name = (row['name'] as String?) ?? '';
    final phone = (row['phone'] as String?) ?? '';
    final address = (row['address'] as String?) ?? '';
    final gender = (row['gender'] as String?) ?? '';
    final blood = (row['blood_group'] as String?) ?? '';
    final regDate = DateTime.tryParse((row['reg_date'] as String?) ?? '');
    final dob = DateTime.tryParse((row['dob'] as String?) ?? '');
    final deletedAt = row['deleted_at'] as String?;
    final admitted = regDate ?? DateTime.now();
    final dobDate = dob ?? admitted;
    final age = _ageFromDob(dobDate);

    return Patient(
      id: id,
      name: name,
      age: age,
      gender: gender,
      phone: phone,
      address: address,
      ward: '-',
      doctor: '-',
      admittedOn: admitted,
      due: 0,
      status: 'Active',
      bloodGroup: blood,
      dob: dobDate,
      archived: deletedAt != null && deletedAt.trim().isNotEmpty,
    );
  }

  int _ageFromDob(DateTime dob) {
    final now = DateTime.now();
    var years = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      years--;
    }
    return years < 0 ? 0 : years;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _patients.where((p) {
      final q = _query.toLowerCase();
      final matches =
          p.name.toLowerCase().contains(q) ||
          p.id.toLowerCase().contains(q) ||
          p.phone.contains(q);
      return _showArchived ? matches && p.archived : matches && !p.archived;
    }).toList();

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            _searchNode.requestFocus(),
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
            _openPatientForm(),
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.maybePop(context),
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEFF6FF),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          toolbarHeight: 0,
          automaticallyImplyLeading: false,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(64),
            child: PatientTopNav(active: AppRoutes.patients),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.lightBlue.shade50,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.people_alt_outlined,
                                    color: Color(0xFF0F6DDC),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Patients',
                                  style: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F6DDC),
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          _PatientsTopBar(
                            query: _query,
                            onQuery: (v) => setState(() => _query = v),
                            onAdd: null,
                            searchNode: _searchNode,
                            showArchived: _showArchived,
                            onToggleArchived: (v) =>
                                setState(() => _showArchived = v),
                          ),
                          const SizedBox(height: 6),
                          if (_loading)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else
                            _PatientsTable(
                              patients: filtered,
                              onEdit: (p) =>
                                  Navigator.of(context).pushReplacementNamed(
                                    AppRoutes.editInvoice,
                                    arguments: p.id,
                                  ),
                              onArchiveToggle: (p) async {
                                final nextArchived = !p.archived;
                                await DatabaseHelper.instance.setPatientArchived(
                                  p.id,
                                  nextArchived,
                                );
                                await _loadPatients();
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        floatingActionButton: null,
      ),
    );
  }

  void _openPatientForm({Patient? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _PatientFormSheet(
        existing: existing,
        onSave: (patient) {
          setState(() {
            if (existing == null) {
              _patients.insert(0, patient);
            } else {
              final idx = _patients.indexWhere((p) => p.id == existing.id);
              if (idx != -1) _patients[idx] = patient;
            }
          });
        },
      ),
    );
  }
}

class _PatientsTopBar extends StatelessWidget {
  const _PatientsTopBar({
    required this.query,
    required this.onQuery,
    this.onAdd,
    required this.searchNode,
    required this.showArchived,
    required this.onToggleArchived,
  });

  final String query;
  final ValueChanged<String> onQuery;
  final VoidCallback? onAdd;
  final FocusNode searchNode;
  final bool showArchived;
  final ValueChanged<bool> onToggleArchived;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.black54, size: 19),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      focusNode: searchNode,
                      onChanged: onQuery,
                      textAlignVertical: TextAlignVertical.center,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        fillColor: Colors.transparent,
                        hintText: 'Search patients by name or ID',
                        isCollapsed: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          FilterChip(
            selected: !showArchived,
            label: const Text('Active'),
            onSelected: (_) => onToggleArchived(false),
            selectedColor: _accent.withValues(alpha: 0.15),
            checkmarkColor: _accent,
          ),
          const SizedBox(width: 6),
          FilterChip(
            selected: showArchived,
            label: const Text('Archived'),
            onSelected: (_) => onToggleArchived(true),
            selectedColor: _info.withValues(alpha: 0.15),
            checkmarkColor: _info,
          ),
          if (onAdd != null) ...[
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: onAdd,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ],
      ),
    );
  }
}

class _PatientsTable extends StatelessWidget {
  const _PatientsTable({
    required this.patients,
    required this.onEdit,
    required this.onArchiveToggle,
  });

  final List<Patient> patients;
  final void Function(Patient) onEdit;
  final void Function(Patient) onArchiveToggle;

  @override
  Widget build(BuildContext context) {
    if (patients.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.group_off, size: 48, color: _muted),
            const SizedBox(height: 12),
            Text(
              'No patients found',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w800,
                color: _text,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 56,
          headingRowColor: WidgetStateProperty.resolveWith(
            (_) => Colors.grey.shade100,
          ),
          dataRowMinHeight: 48,
          dataRowMaxHeight: 48,
          dividerThickness: 0.7,
          columns: const [
            DataColumn(label: Text('Patient ID')),
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Contact')),
            DataColumn(label: Text('Age')),
            DataColumn(label: Text('Gender')),
            DataColumn(label: Text('Blood')),
            DataColumn(label: Text('Registered At')),
            DataColumn(label: Text('Address')),
            DataColumn(label: Text('Actions')),
          ],
          rows: patients.map((p) => _row(p)).toList(),
          border: TableBorder(
            verticalInside: BorderSide(color: Colors.grey.shade300, width: 0.8),
            horizontalInside: BorderSide(
              color: Colors.grey.shade200,
              width: 0.6,
            ),
          ),
        ),
      ),
    );
  }

  DataRow _row(Patient p) {
    int ageYears() {
      final now = DateTime.now();
      var years = now.year - p.dob.year;
      if (now.month < p.dob.month ||
          (now.month == p.dob.month && now.day < p.dob.day)) {
        years--;
      }
      return years;
    }

    return DataRow(
      color: WidgetStateProperty.resolveWith(
        (_) => p.archived ? Colors.grey.shade100 : null,
      ),
      cells: [
        DataCell(
          Text(p.id, style: GoogleFonts.manrope(fontWeight: FontWeight.w800)),
        ),
        DataCell(
          Text(p.name, style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
        ),
        DataCell(Text(p.phone)),
        DataCell(Text(ageYears().toString())),
        DataCell(Text(p.gender)),
        DataCell(Text(p.bloodGroup)),
        DataCell(
          Text(
            '${p.admittedOn.day.toString().padLeft(2, '0')}-${p.admittedOn.month.toString().padLeft(2, '0')}-${p.admittedOn.year}',
          ),
        ),
        DataCell(Text(p.address)),
        DataCell(
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () => onEdit(p),
              ),
              IconButton(
                tooltip: p.archived ? 'Restore' : 'Archive',
                icon: Icon(
                  p.archived ? Icons.undo : Icons.archive_outlined,
                  size: 18,
                ),
                onPressed: () => onArchiveToggle(p),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PatientFormSheet extends StatefulWidget {
  const _PatientFormSheet({this.existing, required this.onSave});
  final Patient? existing;
  final ValueChanged<Patient> onSave;

  @override
  State<_PatientFormSheet> createState() => _PatientFormSheetState();
}

class _PatientFormSheetState extends State<_PatientFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _ward;
  late final TextEditingController _doctor;
  late final TextEditingController _due;
  late final TextEditingController _blood;
  String _gender = 'Male';
  DateTime _admitted = DateTime.now();
  DateTime _dob = DateTime(1990, 1, 1);
  bool _archived = false;

  final _nameNode = FocusNode();
  final _ageNode = FocusNode();
  final _phoneNode = FocusNode();
  final _addressNode = FocusNode();
  final _wardNode = FocusNode();
  final _doctorNode = FocusNode();
  final _bloodNode = FocusNode();
  final _dueNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _age = TextEditingController(text: widget.existing?.age.toString() ?? '');
    _phone = TextEditingController(text: widget.existing?.phone ?? '');
    _address = TextEditingController(text: widget.existing?.address ?? '');
    _ward = TextEditingController(text: widget.existing?.ward ?? '');
    _doctor = TextEditingController(text: widget.existing?.doctor ?? '');
    _due = TextEditingController(
      text: widget.existing?.due.toStringAsFixed(0) ?? '0',
    );
    _blood = TextEditingController(text: widget.existing?.bloodGroup ?? 'A+');
    _gender = widget.existing?.gender ?? 'Male';
    _admitted = widget.existing?.admittedOn ?? DateTime.now();
    _dob = widget.existing?.dob ?? DateTime(1990, 1, 1);
    _archived = widget.existing?.archived ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _phone.dispose();
    _address.dispose();
    _ward.dispose();
    _doctor.dispose();
    _due.dispose();
    _blood.dispose();
    _nameNode.dispose();
    _ageNode.dispose();
    _phoneNode.dispose();
    _addressNode.dispose();
    _wardNode.dispose();
    _doctorNode.dispose();
    _bloodNode.dispose();
    _dueNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).viewInsets;
    return Padding(
      padding: EdgeInsets.only(bottom: padding.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.existing == null ? 'Add patient' : 'Edit patient',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: _text,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _Input(
                  label: 'Full name',
                  controller: _name,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                  focusNode: _nameNode,
                  textInputAction: TextInputAction.next,
                  onSubmitted: () => _ageNode.requestFocus(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _Input(
                        label: 'Age',
                        controller: _age,
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                        focusNode: _ageNode,
                        textInputAction: TextInputAction.next,
                        onSubmitted: () => _phoneNode.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _gender,
                        items: const [
                          DropdownMenuItem(value: 'Male', child: Text('Male')),
                          DropdownMenuItem(
                            value: 'Female',
                            child: Text('Female'),
                          ),
                          DropdownMenuItem(
                            value: 'Other',
                            child: Text('Other'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _gender = v ?? 'Male'),
                        decoration: const InputDecoration(labelText: 'Gender'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _Input(
                  label: 'Phone',
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                  focusNode: _phoneNode,
                  textInputAction: TextInputAction.next,
                  onSubmitted: () => _addressNode.requestFocus(),
                ),
                const SizedBox(height: 10),
                _Input(
                  label: 'Address',
                  controller: _address,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                  focusNode: _addressNode,
                  textInputAction: TextInputAction.next,
                  onSubmitted: () => _wardNode.requestFocus(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _Input(
                        label: 'Ward',
                        controller: _ward,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                        focusNode: _wardNode,
                        textInputAction: TextInputAction.next,
                        onSubmitted: () => _doctorNode.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Input(
                        label: 'Doctor',
                        controller: _doctor,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                        focusNode: _doctorNode,
                        textInputAction: TextInputAction.next,
                        onSubmitted: () => _bloodNode.requestFocus(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _Input(
                        label: 'Blood group',
                        controller: _blood,
                        focusNode: _bloodNode,
                        textInputAction: TextInputAction.next,
                        onSubmitted: () => _dueNode.requestFocus(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Input(
                        label: 'Due amount',
                        controller: _due,
                        keyboardType: TextInputType.number,
                        focusNode: _dueNode,
                        textInputAction: TextInputAction.done,
                        onSubmitted: _save,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      'Admitted on: ${_admitted.day}/${_admitted.month}/${_admitted.year}',
                      style: GoogleFonts.manrope(
                        color: _muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _admitted,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setState(() => _admitted = picked);
                      },
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: const Text('Change'),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'DOB: ${_dob.day}/${_dob.month}/${_dob.year}',
                      style: GoogleFonts.manrope(
                        color: _muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _dob,
                          firstDate: DateTime(1940),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setState(() => _dob = picked);
                      },
                      icon: const Icon(Icons.cake_outlined),
                      label: const Text('Change'),
                    ),
                  ],
                ),
                CheckboxListTile(
                  value: _archived,
                  onChanged: (v) => setState(() => _archived = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Archive this patient'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final patient = Patient(
      id: widget.existing?.id ?? 'P-${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      age: int.tryParse(_age.text.trim()) ?? 0,
      gender: _gender,
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      ward: _ward.text.trim(),
      doctor: _doctor.text.trim(),
      admittedOn: _admitted,
      due: double.tryParse(_due.text.trim()) ?? 0,
      status: widget.existing?.status ?? 'Admitted',
      bloodGroup: _blood.text.trim(),
      dob: _dob,
      archived: _archived,
    );
    widget.onSave(patient);
    Navigator.pop(context);
  }
}

class _Input extends StatelessWidget {
  const _Input({
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
  });
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      focusNode: focusNode,
      textInputAction: textInputAction,
      onFieldSubmitted: (_) => onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}


