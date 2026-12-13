import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class LaboratoryScreen extends StatefulWidget {
  const LaboratoryScreen({super.key});

  @override
  State<LaboratoryScreen> createState() => _LaboratoryScreenState();
}

class _LaboratoryScreenState extends State<LaboratoryScreen> {
  final _pidCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageYCtrl = TextEditingController();
  final _ageMCtrl = TextEditingController();
  final _ageDCtrl = TextEditingController();
  final _sexCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _invoiceCtrl = TextEditingController(text: 'LAB-260401');
  final _dateCtrl = TextEditingController(text: '24-Mar-2026');
  final _sampleCtrl = TextEditingController(text: 'Blood');
  final _barcodeCtrl = TextEditingController(text: 'BAR-9021');
  final _testSearchCtrl = TextEditingController();

  final _tests = <Map<String, dynamic>>[
    {'code': 'LAB-101', 'name': 'CBC', 'sample': 'Blood', 'status': 'Pending', 'charge': 450},
    {'code': 'LAB-205', 'name': 'CRP', 'sample': 'Blood', 'status': 'Processing', 'charge': 380},
    {'code': 'LAB-330', 'name': 'Urine R/E', 'sample': 'Urine', 'status': 'Delivered', 'charge': 300},
  ];

  final _recent = List.generate(
    6,
    (i) => {
      'invoice': 'LAB-26040$i',
      'name': 'Patient $i',
      'date': '24-Mar-2026',
      'status': i.isEven ? 'Processing' : 'Delivered',
    },
  );

  @override
  void dispose() {
    _pidCtrl.dispose();
    _nameCtrl.dispose();
    _ageYCtrl.dispose();
    _ageMCtrl.dispose();
    _ageDCtrl.dispose();
    _sexCtrl.dispose();
    _phoneCtrl.dispose();
    _doctorCtrl.dispose();
    _addressCtrl.dispose();
    _invoiceCtrl.dispose();
    _dateCtrl.dispose();
    _sampleCtrl.dispose();
    _barcodeCtrl.dispose();
    _testSearchCtrl.dispose();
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(),
                    const SizedBox(height: 12),
                    _body(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Text('Laboratory',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next Field, Tab = Next, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.print_outlined, size: 18),
          label: const Text('Print Barcode'),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.save_alt_outlined, size: 18),
          label: const Text('Save & Print'),
        ),
      ],
    );
  }

  Widget _body() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 1200;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    _patientCard(),
                    const SizedBox(height: 12),
                    _testsCard(),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _recentCard(),
                    const SizedBox(height: 12),
                    _paymentCard(),
                  ],
                ),
              ),
            ],
          );
        } else {
          return Column(
            children: [
              _patientCard(),
              const SizedBox(height: 12),
              _testsCard(),
              const SizedBox(height: 12),
              _recentCard(),
              const SizedBox(height: 12),
              _paymentCard(),
            ],
          );
        }
      },
    );
  }

  Widget _patientCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patient & Sample', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('P. ID', _pidCtrl, width: 170, hint: 'Search patient...'),
                _input('Invoice', _invoiceCtrl, width: 150),
                _dateField(_dateCtrl, width: 150),
                _input('Sample Type', _sampleCtrl, width: 160),
                _input('Barcode', _barcodeCtrl, width: 160),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('Name', _nameCtrl, width: 220),
                _input('Sex', _sexCtrl, width: 120),
                _ageFields(),
                _input('Contact', _phoneCtrl, width: 180),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('Doctor', _doctorCtrl, width: 220, hint: 'Search doctor...'),
                SizedBox(
                  width: 360,
                  child: TextField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(labelText: 'Address', isDense: true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _ageFields() {
    return SizedBox(
      width: 200,
      child: Row(
        children: [
          Expanded(child: _smallInput('Y', _ageYCtrl)),
          const SizedBox(width: 6),
          Expanded(child: _smallInput('M', _ageMCtrl)),
          const SizedBox(width: 6),
          Expanded(child: _smallInput('D', _ageDCtrl)),
        ],
      ),
    );
  }

  Widget _testsCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Text('Lab Tests', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                const Spacer(),
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _testSearchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Search test code or name...',
                      isDense: true,
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Test'),
                )
              ],
            ),
          ),
          const Divider(height: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 44,
              dataRowMinHeight: 48,
              dataRowMaxHeight: 48,
              columns: const [
                DataColumn(label: Text('Code')),
                DataColumn(label: Text('Test Name')),
                DataColumn(label: Text('Sample')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Charge')),
                DataColumn(label: SizedBox()),
              ],
              rows: _tests.map((r) {
                return DataRow(
                  cells: [
                    DataCell(Text(r['code'])),
                    DataCell(Text(r['name'])),
                    DataCell(Text(r['sample'])),
                    DataCell(_statusChip(r['status'])),
                    DataCell(Text(r['charge'].toString())),
                    const DataCell(Icon(Icons.close, color: Colors.red)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text('Recent Samples', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          SizedBox(
            height: 260,
            child: ListView.builder(
              itemCount: _recent.length,
              itemBuilder: (context, i) {
                final r = _recent[i];
                return ListTile(
                  dense: true,
                  title: Text('${r['invoice']} - ${r['name']}', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                  subtitle: Text((r['date'] ?? '').toString()),
                  trailing: _statusChip((r['status'] ?? '').toString()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    final total = _tests.fold<int>(0, (p, e) => p + (e['charge'] as int));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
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
            _summaryRow('Total Amount', total),
            _summaryRow('Discount', 0),
            _summaryRow('Payable Amount', total),
            _summaryRow('Paid Amount', 0),
            _summaryRow('Due Amount', total, highlight: true),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.save_alt_outlined),
                label: const Text('Save & Print'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    late Color color;
    switch (status) {
      case 'Delivered':
        color = AppColors.success;
        break;
      case 'Processing':
        color = AppColors.warning;
        break;
      default:
        color = AppColors.secondary;
    }
    return Chip(
      label: Text(status, style: GoogleFonts.manrope(color: Colors.white, fontWeight: FontWeight.w700)),
      backgroundColor: color,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
  }

  Widget _summaryRow(String label, int value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          Text(
            value.toString(),
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w800,
              color: highlight ? Colors.red : AppColors.dark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(String label, TextEditingController ctrl, {double? width, String? hint}) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label, hintText: hint, isDense: true),
      ),
    );
  }

  Widget _dateField(TextEditingController ctrl, {double? width}) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctrl,
        readOnly: true,
        decoration: const InputDecoration(
          labelText: 'Date',
          isDense: true,
          suffixIcon: Icon(Icons.calendar_month_outlined, size: 18),
        ),
      ),
    );
  }

  Widget _smallInput(String hint, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(hintText: hint, isDense: true),
    );
  }
}



