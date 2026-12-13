import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class HospitalAdmissionScreen extends StatefulWidget {
  const HospitalAdmissionScreen({super.key});

  @override
  State<HospitalAdmissionScreen> createState() => _HospitalAdmissionScreenState();
}

class _HospitalAdmissionScreenState extends State<HospitalAdmissionScreen> {
  final _patientSearchCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageYCtrl = TextEditingController();
  final _ageMCtrl = TextEditingController();
  final _ageDCtrl = TextEditingController();
  final _sexCtrl = TextEditingController();
  final _bloodCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _pcpCtrl = TextEditingController();
  final _admitDoctorCtrl = TextEditingController();
  final _consultantDoctorCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _bedSearchCtrl = TextEditingController();
  final _guardianCareOfCtrl = TextEditingController();
  final _guardianRelationCtrl = TextEditingController();
  final _payCtrl = TextEditingController(text: '0');

  @override
  void dispose() {
    _patientSearchCtrl.dispose();
    _nameCtrl.dispose();
    _ageYCtrl.dispose();
    _ageMCtrl.dispose();
    _ageDCtrl.dispose();
    _sexCtrl.dispose();
    _bloodCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _dobCtrl.dispose();
    _pcpCtrl.dispose();
    _admitDoctorCtrl.dispose();
    _consultantDoctorCtrl.dispose();
    _remarksCtrl.dispose();
    _bedSearchCtrl.dispose();
    _guardianCareOfCtrl.dispose();
    _guardianRelationCtrl.dispose();
    _payCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      body: SafeArea(
        child: Row(
          children: [
            const SizedBox.shrink(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hospital Admission',
                        style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 1200;
                          return Flex(
                            direction: isWide ? Axis.horizontal : Axis.vertical,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      _admissionFormCard(),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  children: [
                                    _searchResultsCard(),
                                    const SizedBox(height: 12),
                                    _paymentSummary(),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _admissionFormCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hospital Admission Form', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _patientDetails(),
            const SizedBox(height: 16),
            _bedAssignment(),
            const SizedBox(height: 16),
            _guardianInfo(),
            const SizedBox(height: 16),
            _relationList(),
            const SizedBox(height: 16),
            _actionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _patientDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Patient Details', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _patientLeft()),
            const SizedBox(width: 12),
            Expanded(child: _patientRight()),
          ],
        ),
      ],
    );
  }

  Widget _patientLeft() {
    return Column(
      children: [
        _rowInput('P. ID', _patientSearchCtrl, hint: 'Search patient...'),
        _rowInput('Name *', _nameCtrl, hint: 'Name'),
        _ageInputs(),
        _rowInput('Sex *', _sexCtrl, hint: 'Select Sex'),
        _rowInput('B. Group', _bloodCtrl, hint: 'Select Blood Group'),
        _rowInput('Contact *', _contactCtrl, hint: 'Phone'),
        _rowTextarea('Address', _addressCtrl),
      ],
    );
  }

  Widget _patientRight() {
    return Column(
      children: [
        _rowInput('DOB', _dobCtrl, hint: 'yyyy-mm-dd'),
        _rowInput('P.C.P', _pcpCtrl, hint: 'Search PCP...'),
        _rowInput('Admit Doctor', _admitDoctorCtrl, hint: 'Search Admit Doctor...'),
        _rowInput('Cons. Doctor', _consultantDoctorCtrl, hint: 'Search Consultant Doctor...'),
        _rowTextarea('Remarks', _remarksCtrl, lines: 3),
      ],
    );
  }

  Widget _ageInputs() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 70, child: Text('Age *', style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          const SizedBox(width: 6),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _smallInput('Y', _ageYCtrl)),
                const SizedBox(width: 6),
                Expanded(child: _smallInput('M', _ageMCtrl)),
                const SizedBox(width: 6),
                Expanded(child: _smallInput('D', _ageDCtrl)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bedAssignment() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bed Assignment', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _rowInput('Bed No *', _bedSearchCtrl, hint: 'Search bed...')),
            const SizedBox(width: 12),
            Expanded(child: _readOnlyField('Bed Type', '')),
            const SizedBox(width: 12),
            Expanded(child: _readOnlyField('Charge', '')),
          ],
        ),
      ],
    );
  }

  Widget _guardianInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _rowInput('Guardian C/O *', _guardianCareOfCtrl, hint: 'Guardian Name')),
            const SizedBox(width: 12),
            Expanded(child: _rowInput('Relation C/O', _guardianRelationCtrl, hint: 'Relation')),
          ],
        ),
      ],
    );
  }

  Widget _relationList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Relation with Patient', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Add Guardian'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text('No additional guardians added', style: GoogleFonts.manrope(color: Colors.grey.shade700)),
        ),
      ],
    );
  }

  Widget _actionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade500),
          onPressed: () {},
          icon: const Icon(Icons.close),
          label: const Text('Cancel'),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.save),
          label: const Text('Save'),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
          onPressed: () {},
          icon: const Icon(Icons.print),
          label: const Text('Save & Print'),
        ),
      ],
    );
  }

  Widget _searchResultsCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text('Search Results', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          SizedBox(
            height: 420,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search, color: Colors.grey.shade500, size: 48),
                  Text('Select a search type', style: GoogleFonts.manrope(color: Colors.grey.shade700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentSummary() {
    final total = 2500;
    final paid = double.tryParse(_payCtrl.text) ?? 0;
    final due = (total - paid).clamp(0, double.infinity);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.calculate_outlined, color: AppColors.success),
                ),
                const SizedBox(width: 8),
                Text('Payment Summary', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.success)),
              ],
            ),
            const SizedBox(height: 12),
            _summaryRow('Total', total),
            _summaryRow('Paid', paid, color: Colors.green),
            _summaryRow('Due', due, color: Colors.red),
            const Divider(height: 20),
            Text('Collect Payment', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            TextField(
              controller: _payCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'Enter amount'),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Collect Payment'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, num value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          Text(value.toStringAsFixed(0),
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: color ?? AppColors.dark)),
        ],
      ),
    );
  }

  Widget _rowInput(String label, TextEditingController ctrl, {String? hint}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: ctrl,
              decoration: InputDecoration(hintText: hint ?? label, isDense: true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowTextarea(String label, TextEditingController ctrl, {int lines = 2}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: ctrl,
              maxLines: lines,
              decoration: InputDecoration(hintText: '...', isDense: true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallInput(String hint, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(hintText: hint, isDense: true),
    );
  }

  Widget _readOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(value, style: GoogleFonts.manrope(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}


