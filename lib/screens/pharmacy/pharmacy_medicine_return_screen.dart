import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class PharmacyMedicineReturnScreen extends StatefulWidget {
  const PharmacyMedicineReturnScreen({super.key});

  @override
  State<PharmacyMedicineReturnScreen> createState() => _PharmacyMedicineReturnScreenState();
}

class _PharmacyMedicineReturnScreenState extends State<PharmacyMedicineReturnScreen> {
  final _invoiceCtrl = TextEditingController();
  final _pidCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: '24-Mar-2026');
  final _reasonCtrl = TextEditingController(text: 'Patient return');

  final _itemSearchCtrl = TextEditingController();

  final _items = <Map<String, dynamic>>[
    {'code': 'MED-001', 'name': 'Paracetamol 500mg', 'qty': 2, 'price': 25.0, 'refundable': true},
    {'code': 'MED-144', 'name': 'Ceftriaxone 1g', 'qty': 1, 'price': 120.0, 'refundable': false},
  ];

  @override
  void dispose() {
    _invoiceCtrl.dispose();
    _pidCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dateCtrl.dispose();
    _reasonCtrl.dispose();
    _itemSearchCtrl.dispose();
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
                    _header(context),
                    const SizedBox(height: 12),
                    _infoCard(),
                    const SizedBox(height: 12),
                    _itemsCard(),
                    const SizedBox(height: 12),
                    _refundCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Text('Pharmacy · Medicine Return',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next, Tab = Next Field, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.pharmacySales),
              child: const Text('Sales'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.pharmacyDue),
              child: const Text('Due Collection'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.pharmacyStockIn),
              child: const Text('Stock In'),
            ),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.save_alt_outlined, size: 18),
              label: const Text('Save & Print'),
            ),
          ],
        )
      ],
    );
  }

  Widget _infoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Return Information', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('Invoice No', _invoiceCtrl, width: 160),
                _input('Patient ID', _pidCtrl, width: 170),
                _input('Patient Name', _nameCtrl, width: 220),
                _input('Phone', _phoneCtrl, width: 170),
                _dateField('Date', _dateCtrl, width: 160),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonCtrl,
              decoration: const InputDecoration(labelText: 'Reason', isDense: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemsCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Text('Items', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                const Spacer(),
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _itemSearchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Search item code / name...',
                      isDense: true,
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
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
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Price')),
                DataColumn(label: Text('Refundable')),
                DataColumn(label: Text('Total')),
                DataColumn(label: SizedBox()),
              ],
              rows: _items.map((r) {
                final total = (r['qty'] as int) * (r['price'] as double);
                return DataRow(
                  cells: [
                    DataCell(Text(r['code'])),
                    DataCell(Text(r['name'])),
                    DataCell(Text(r['qty'].toString())),
                    DataCell(Text(r['price'].toStringAsFixed(2))),
                    DataCell(_refundableChip(r['refundable'] as bool)),
                    DataCell(Text(total.toStringAsFixed(2))),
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

  Widget _refundCard() {
    final refundable = _items.where((e) => e['refundable'] == true);
    final subtotal = refundable.fold<double>(0, (p, e) => p + (e['qty'] as int) * (e['price'] as double));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.undo_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('Refund Summary', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 12),
            _summaryRow('Refundable Items', refundable.length),
            _summaryRow('Refund Amount', subtotal, highlight: true),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(labelText: 'Refund Method', isDense: true, hintText: 'Cash/Bank'),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(labelText: 'Remarks', isDense: true),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.save_alt_outlined),
                label: const Text('Process Refund'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, num value, {bool highlight = false}) {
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

  Widget _refundableChip(bool ok) {
    return Chip(
      label: Text(ok ? 'Yes' : 'No', style: GoogleFonts.manrope(color: Colors.white, fontWeight: FontWeight.w700)),
      backgroundColor: ok ? AppColors.success : AppColors.danger,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
  }

  Widget _input(String label, TextEditingController ctrl, {double? width}) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label, isDense: true),
      ),
    );
  }

  Widget _dateField(String label, TextEditingController ctrl, {double? width}) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctrl,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          suffixIcon: const Icon(Icons.calendar_month_outlined, size: 18),
        ),
      ),
    );
  }
}


