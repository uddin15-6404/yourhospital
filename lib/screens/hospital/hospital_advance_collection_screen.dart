import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class HospitalAdvanceCollectionScreen extends StatefulWidget {
  const HospitalAdvanceCollectionScreen({super.key});

  @override
  State<HospitalAdvanceCollectionScreen> createState() => _HospitalAdvanceCollectionScreenState();
}

class _HospitalAdvanceCollectionScreenState extends State<HospitalAdvanceCollectionScreen> {
  final _admissionSearchCtrl = TextEditingController();
  final _patientNameCtrl = TextEditingController(text: 'Jane Doe');
  final _patientPhoneCtrl = TextEditingController(text: '01711-000000');
  final _admissionDateCtrl = TextEditingController(text: '24/03/2026');
  final _currentBedCtrl = TextEditingController(text: 'B-12');
  final _currentBedTypeCtrl = TextEditingController(text: 'General');
  final _advanceAmountCtrl = TextEditingController(text: '0');
  final _remarksCtrl = TextEditingController();

  final _searchResults = List.generate(
    6,
    (i) => {
      'admission': 'ADM-2601$i',
      'patient': 'Patient $i',
      'pid': 'P-2601$i',
      'phone': '01711-000$i',
      'currentBed': 'B-$i',
      'currentType': i.isEven ? 'General' : 'Private',
    },
  );

  @override
  void dispose() {
    _admissionSearchCtrl.dispose();
    _patientNameCtrl.dispose();
    _patientPhoneCtrl.dispose();
    _admissionDateCtrl.dispose();
    _currentBedCtrl.dispose();
    _currentBedTypeCtrl.dispose();
    _advanceAmountCtrl.dispose();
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
                    Text('Advance Collection',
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
                                  child: _formCard(),
                                ),
                              ),
                              SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  children: [
                                    _searchResultsCard(),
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
            Text('Advance Collection Form', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            _patientDetails(),
            const SizedBox(height: 16),
            _advanceDetails(),
            const SizedBox(height: 16),
            _summary(),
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
                  _rowInput('Patient Name', _patientNameCtrl, readOnly: true),
                  _rowInput('Contact', _patientPhoneCtrl, readOnly: true),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  _rowInput('Admission Date', _admissionDateCtrl, readOnly: true),
                  _rowInput('Current Bed', _currentBedCtrl, readOnly: true),
                  _rowInput('Bed Type', _currentBedTypeCtrl, readOnly: true),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _advanceDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Advance Collection Details', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _rowInput('Advance Amount *', _advanceAmountCtrl, hint: 'Enter amount...', keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: _rowTextarea('Remarks', _remarksCtrl, lines: 2)),
          ],
        ),
      ],
    );
  }

  Widget _summary() {
    final amount = double.tryParse(_advanceAmountCtrl.text) ?? 0;
    return amount > 0
        ? Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Collection Summary', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
                  const SizedBox(height: 6),
                  Text('Patient: ${_patientNameCtrl.text} (ADM-XXXX)', style: GoogleFonts.manrope(fontWeight: FontWeight.w600)),
                  Text('Advance Amount: ৳${amount.toStringAsFixed(2)}',
                      style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: AppColors.success)),
                ],
              ),
            ),
          )
        : const SizedBox.shrink();
  }

  Widget _actionButtons() {
    final amount = double.tryParse(_advanceAmountCtrl.text) ?? 0;
    final canSave = amount > 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade500),
          onPressed: () {},
          icon: const Icon(Icons.close),
          label: const Text('Cancel'),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          onPressed: canSave ? () {} : null,
          icon: const Icon(Icons.save),
          label: const Text('Save'),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
          onPressed: canSave ? () {} : null,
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
            child: _searchResults.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search, color: Colors.grey.shade500, size: 42),
                        Text('No results found', style: GoogleFonts.manrope(color: Colors.grey.shade700)),
                        Text('Search for admissions to collect advance', style: GoogleFonts.manrope(color: Colors.grey.shade500)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, i) {
                      final r = _searchResults[i];
                      return ListTile(
                        dense: true,
                        onTap: () {},
                        title: Text(r['patient']!, style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
                        subtitle: Text('${r['pid']} · ${r['phone']}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(r['admission']!, style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                            Text('Bed: ${r['currentBed']} (${r['currentType']})', style: GoogleFonts.manrope(color: Colors.black54)),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _rowInput(String label, TextEditingController ctrl,
      {String? hint, bool readOnly = false, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: ctrl,
              readOnly: readOnly,
              keyboardType: keyboardType,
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
          SizedBox(width: 120, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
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
}


