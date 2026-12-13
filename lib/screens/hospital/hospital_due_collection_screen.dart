import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class HospitalDueCollectionScreen extends StatefulWidget {
  const HospitalDueCollectionScreen({super.key});

  @override
  State<HospitalDueCollectionScreen> createState() => _HospitalDueCollectionScreenState();
}

class _HospitalDueCollectionScreenState extends State<HospitalDueCollectionScreen> {
  final _admissionSearchCtrl = TextEditingController();
  final _collectionAmountCtrl = TextEditingController(text: '0');
  final _remarksCtrl = TextEditingController();

  // stubs
  String patientName = 'Jane Doe';
  String patientPhone = '01711-000000';
  String admissionDate = '24/03/2026';
  num totalAmount = 5200;
  num payableAmount = 4800;
  num paidAmount = 1200;

  final _searchResults = List.generate(
    5,
    (i) => {
      'admission': 'ADM-2602$i',
      'patient': 'Patient $i',
      'pid': 'P-2602$i',
      'phone': '01711-00$i',
      'bed': 'B-$i',
      'type': i.isEven ? 'General' : 'Private',
      'total': 5000 + i * 100,
      'payable': 4500 + i * 100,
      'paid': 1200 + i * 50,
    },
  );

  @override
  void dispose() {
    _admissionSearchCtrl.dispose();
    _collectionAmountCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  num get dueAmount => (payableAmount - paidAmount).clamp(0, double.infinity);

  @override
  Widget build(BuildContext context) {
    final remainingDue =
        (dueAmount - (double.tryParse(_collectionAmountCtrl.text) ?? 0)).clamp(0, double.infinity);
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
                    Text('Due Collection',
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
                                child: _leftForm(remainingDue),
                              ),
                              SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                              Expanded(
                                flex: 2,
                                child: _rightSide(remainingDue),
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

  Widget _leftForm(num remainingDue) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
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
                            _readOnly('Patient Name', patientName),
                            _readOnly('Contact', patientPhone),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            _readOnly('Admission Date', admissionDate),
                            _readOnly('Total', _fmt(totalAmount)),
                            _readOnly('Payable', _fmt(payableAmount)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rightSide(num remainingDue) {
    return Column(
      children: [
        _searchResultsCard(),
        const SizedBox(height: 12),
        _paymentSummary(remainingDue),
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
                        Text('Search for admissions to collect dues', style: GoogleFonts.manrope(color: Colors.grey.shade500)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, i) {
                      final r = _searchResults[i];
                      final payable = (r['payable'] as num);
                      final paid = (r['paid'] as num);
                      return ListTile(
                        dense: true,
                        onTap: () {},
                        title: Text(r['patient'] as String, style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
                        subtitle: Text('${r['pid']} · ${r['phone']} · Bed: ${r['bed']}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(r['admission'] as String, style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                            Text('Due: ${_fmt(payable - paid)}',
                                style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: Colors.red)),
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

  Widget _paymentSummary(num remainingDue) {
    final newDue = remainingDue;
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
            _summaryRow('Total', _fmt(totalAmount)),
            _summaryRow('Payable', _fmt(payableAmount), color: AppColors.primary),
            _summaryRow('Paid', _fmt(paidAmount), color: Colors.green),
            _summaryRow('Due', _fmt(dueAmount), color: Colors.red),
            const Divider(height: 20),
            _rowInput('Collection Amount', _collectionAmountCtrl, hint: '0', keyboardType: TextInputType.number),
            _summaryRow('Remaining Due', _fmt(newDue), color: Colors.red),
            const SizedBox(height: 8),
            TextField(
              controller: _remarksCtrl,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Remarks'),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  onPressed: () {},
                  icon: const Icon(Icons.save),
                  label: const Text('Save'),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.print),
                  label: const Text('Save & Print'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  String _fmt(num v) => '৳${v.toStringAsFixed(0)}';

  Widget _rowInput(String label, TextEditingController ctrl,
      {String? hint, bool readOnly = false, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 140, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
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

  Widget _readOnly(String label, String value) {
    return _rowInput(label, TextEditingController(text: value), readOnly: true);
  }

  Widget _summaryRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          Text(value, style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: color ?? AppColors.dark)),
        ],
      ),
    );
  }
}


