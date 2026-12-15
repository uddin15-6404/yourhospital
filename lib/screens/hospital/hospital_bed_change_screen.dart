import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
import 'hospital_bed_picker.dart';
import 'hospital_page_body.dart';
import 'hospital_sample_beds.dart';
import 'hospital_top_nav.dart';

class HospitalBedChangeScreen extends StatefulWidget {
  const HospitalBedChangeScreen({super.key});

  @override
  State<HospitalBedChangeScreen> createState() =>
      _HospitalBedChangeScreenState();
}

class _HospitalBedChangeScreenState extends State<HospitalBedChangeScreen> {
  final _searchCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  final _payCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  SampleAdmission? _admission;
  HospitalBed? _newBed;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _reasonCtrl.dispose();
    _payCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  // ---- Calculations -------------------------------------------------------

  double get _total => _newBed?.charge ?? 0;
  double get _paid => (double.tryParse(_payCtrl.text) ?? 0).clamp(0, _total);
  double get _due => _total - _paid;

  List<SampleAdmission> get _matches {
    final query = _searchCtrl.text.trim().toLowerCase();
    return sampleAdmissions.where((a) {
      final text = '${a.number} ${a.patient} ${a.phone} ${a.bed.number}';
      return text.toLowerCase().contains(query);
    }).toList();
  }

  String _money(double value) => value.toStringAsFixed(0);

  // ---- Actions ------------------------------------------------------------

  void _showMessage(String text, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  void _save() {
    final missing = [
      if (_admission == null) 'Patient',
      if (_newBed == null) 'New Bed',
    ];
    if (missing.isNotEmpty) {
      _showMessage('Please select: ${missing.join(', ')}', Colors.red.shade700);
      return;
    }
    // TODO: send to the backend once the bed change API is available.
    _showMessage(
      'Form is complete. Design preview only, nothing was saved.',
      AppColors.success,
    );
  }

  void _reset() =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.hospitalBedChange);

  // ---- UI -----------------------------------------------------------------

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

  Widget _card(List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  Widget _info(String label, String? value) => Expanded(
    child: InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: Text(
        value ?? '—',
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
      ),
    ),
  );

  Widget _infoRow(List<Widget> fields) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          fields[i],
        ],
      ],
    ),
  );

  Widget _patientCard() {
    final matches = _matches;
    return _card([
      _heading('Admitted Patient *'),
      TextField(
        controller: _searchCtrl,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Search name, admission no, phone or bed',
          prefixIcon: Icon(Icons.search, size: 20),
        ),
      ),
      const SizedBox(height: 6),
      if (matches.isEmpty)
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text('No admitted patient found'),
        ),
      for (final a in matches)
        ListTile(
          dense: true,
          selected: _admission == a,
          selectedTileColor: AppColors.primary.withValues(alpha: 0.08),
          leading: const Icon(Icons.person_outline),
          title: Text(
            a.patient,
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('${a.number} · ${a.phone}'),
          trailing: Text('${a.bed.number} · ${a.bed.type}'),
          onTap: () => setState(() => _admission = a),
        ),
      const Divider(height: 24),
      _infoRow([
        _info('Patient Name', _admission?.patient),
        _info('Admission No', _admission?.number),
        _info('Contact', _admission?.phone),
      ]),
      _infoRow([
        _info('Current Bed', _admission?.bed.number),
        _info('Bed Type', _admission?.bed.type),
        _info(
          'Charge Per Day',
          _admission == null ? null : _money(_admission!.bed.charge),
        ),
      ]),
    ]);
  }

  Widget _newBedCard() => _card([
    _heading('New Bed *'),
    HospitalBedPicker(
      selected: _newBed,
      onChanged: (bed) => setState(() => _newBed = bed),
    ),
    const SizedBox(height: 12),
    _infoRow([
      _info('New Bed', _newBed?.number),
      _info('Bed Type', _newBed?.type),
      _info('Charge Per Day', _newBed == null ? null : _money(_newBed!.charge)),
    ]),
    TextField(
      controller: _reasonCtrl,
      maxLines: 3,
      decoration: const InputDecoration(labelText: 'Reason for bed change'),
    ),
  ]);

  Widget _changeCard() {
    final from = _admission?.bed;
    final to = _newBed;
    final children = <Widget>[_heading('Bed Change Summary')];
    if (from == null || to == null) {
      children.add(const Text('Select a patient and a new bed'));
    } else {
      final difference = to.charge - from.charge;
      final (text, color) = difference > 0
          ? ('+${_money(difference)} (Increase)', Colors.red.shade700)
          : difference < 0
          ? ('-${_money(-difference)} (Decrease)', Colors.green.shade700)
          : ('No change', AppColors.dark);
      children.addAll([
        _summaryRow('From ${from.number} (${from.type})', _money(from.charge)),
        _summaryRow('To ${to.number} (${to.type})', _money(to.charge)),
        const Divider(),
        _summaryRow('Difference per day', text, color: color),
      ]);
    }
    return _card(children);
  }

  Widget _summaryRow(String label, String value, {Color? color}) => Padding(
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
          value,
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w800,
            color: color ?? AppColors.dark,
          ),
        ),
      ],
    ),
  );

  Widget _paymentCard() => _card([
    _heading('Payment Summary'),
    _summaryRow('Total', _money(_total)),
    _summaryRow('Paid', _money(_paid), color: Colors.green),
    _summaryRow('Due', _money(_due), color: Colors.red),
    const SizedBox(height: 10),
    TextField(
      controller: _payCtrl,
      textAlign: TextAlign.right,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(labelText: 'Pay Now'),
      onChanged: (_) => setState(() {}),
    ),
    const SizedBox(height: 10),
    TextField(
      controller: _remarksCtrl,
      maxLines: 2,
      decoration: const InputDecoration(labelText: 'Remarks'),
    ),
    const SizedBox(height: 12),
    ElevatedButton.icon(
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
      onPressed: _save,
      icon: const Icon(Icons.save),
      label: const Text('Save Bed Change'),
    ),
    const SizedBox(height: 8),
    OutlinedButton.icon(
      onPressed: _reset,
      icon: const Icon(Icons.close),
      label: const Text('Clear Form'),
    ),
  ]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: const HospitalTopNav(active: AppRoutes.hospitalBedChange),
      ),
      body: SafeArea(
        child: HospitalPageBody(
          title: 'Bed Change',
          left: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _patientCard(),
              const SizedBox(height: 12),
              _newBedCard(),
            ],
          ),
          right: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _changeCard(),
              const SizedBox(height: 12),
              _paymentCard(),
            ],
          ),
        ),
      ),
    );
  }
}
