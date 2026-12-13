import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class HospitalBedChangeScreen extends StatefulWidget {
  const HospitalBedChangeScreen({super.key});

  @override
  State<HospitalBedChangeScreen> createState() => _HospitalBedChangeScreenState();
}

class _HospitalBedChangeScreenState extends State<HospitalBedChangeScreen> {
  final _admissionSearchCtrl = TextEditingController();
  final _bedSearchCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  final _payCtrl = TextEditingController(text: '0');
  final _remarksCtrl = TextEditingController();

  final _searchResults = List.generate(
    6,
    (i) => {
      'admission': 'ADM-2601$i',
      'patient': 'Patient $i',
      'pid': 'P-2601$i',
      'phone': '01711-000$i',
      'currentBed': 'B-$i',
      'currentType': 'General',
    },
  );

  final _beds = List.generate(
    5,
    (i) => {
      'bed': 'NB-$i',
      'type': i.isEven ? 'Private' : 'General',
      'charge': 800 + i * 120,
      'status': 'Available',
    },
  );

  @override
  void dispose() {
    _admissionSearchCtrl.dispose();
    _bedSearchCtrl.dispose();
    _reasonCtrl.dispose();
    _payCtrl.dispose();
    _remarksCtrl.dispose();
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
                    Text('Bed Change', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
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
                                  child: _formCard(),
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

  Widget _formCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bed Change Form', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _patientDetails(),
            const SizedBox(height: 16),
            _newBedAssignment(),
            const SizedBox(height: 16),
            _reasonSection(),
            const SizedBox(height: 16),
            _summaryAlert(),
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
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _rowInput('Admission No *', _admissionSearchCtrl, hint: 'Search admission...'),
                  _readOnlyRow('Patient Name', 'Jane Doe'),
                  _readOnlyRow('Contact', '01711-000000'),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  _readOnlyRow('Current Bed', 'B-12'),
                  _readOnlyRow('Bed Type', 'General'),
                  _readOnlyRow('Current Charge', '৳800'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _newBedAssignment() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('New Bed Assignment', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _rowInput('New Bed *', _bedSearchCtrl, hint: 'Search available bed...')),
            const SizedBox(width: 12),
            Expanded(child: _readOnlyRow('Bed Type', 'Private')),
          ],
        ),
        const SizedBox(height: 8),
        _readOnlyRow('New Charge', '৳1,200'),
      ],
    );
  }

  Widget _reasonSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reason', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
        const SizedBox(height: 6),
        TextField(
          controller: _reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Enter reason for bed change...'),
        ),
      ],
    );
  }

  Widget _summaryAlert() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bed Change Summary', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
            const SizedBox(height: 6),
            Text('From: Bed B-12 (General) - ৳800', style: GoogleFonts.manrope(fontWeight: FontWeight.w600)),
            Text('To: Bed NB-1 (Private) - ৳1200', style: GoogleFonts.manrope(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Charge Difference: +৳400 (Increase)',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: Colors.red.shade700)),
          ],
        ),
      ),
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
            height: 320,
            child: ListView(
              children: [
                ..._searchResults.map((r) => ListTile(
                      dense: true,
                      onTap: () {},
                      title: Text(r['patient']!, style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
                      subtitle: Text('${r['pid']} · ${r['phone']} · Current Bed: ${r['currentBed']}'),
                      trailing: Chip(
                        label: Text(r['admission']!, style: const TextStyle(color: Colors.white, fontSize: 11)),
                        backgroundColor: AppColors.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )),
                ..._beds.map((b) => ListTile(
                      dense: true,
                      onTap: () {},
                      title: Text('Bed: ${b['bed']}', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
                      subtitle: Text('${b['type']} · Status: ${b['status']}'),
                      trailing: Text('৳${b['charge']}', style: GoogleFonts.manrope(fontWeight: FontWeight.w800)),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentSummary() {
    final total = 1200;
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
            TextField(
              controller: _remarksCtrl,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Remarks'),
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
          SizedBox(width: 120, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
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

  Widget _readOnlyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(value, style: GoogleFonts.manrope(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}



