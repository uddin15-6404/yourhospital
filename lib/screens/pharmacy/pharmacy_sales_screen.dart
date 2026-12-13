import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class PharmacySalesScreen extends StatefulWidget {
  const PharmacySalesScreen({super.key});

  @override
  State<PharmacySalesScreen> createState() => _PharmacySalesScreenState();
}

class _PharmacySalesScreenState extends State<PharmacySalesScreen> {
  final _pidCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _ageYCtrl = TextEditingController();
  final _ageMCtrl = TextEditingController();
  final _ageDCtrl = TextEditingController();
  final _sexCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  final _invoiceCtrl = TextEditingController(text: 'PS-260401');
  final _dateCtrl = TextEditingController(text: '24-Mar-2026');

  final _itemSearchCtrl = TextEditingController();

  final _items = <Map<String, dynamic>>[
    {'code': 'MED-001', 'name': 'Paracetamol 500mg', 'qty': 2, 'price': 25.0, 'discount': 0},
    {'code': 'MED-144', 'name': 'Ceftriaxone 1g', 'qty': 1, 'price': 120.0, 'discount': 10},
  ];

  final _recent = List.generate(
    6,
    (i) => {
      'invoice': 'PS-26040$i',
      'name': 'Patient $i',
      'pid': 'P-26010$i',
      'date': '24-Mar-2026',
      'amount': 350 + i * 40,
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
    _addressCtrl.dispose();
    _doctorCtrl.dispose();
    _invoiceCtrl.dispose();
    _dateCtrl.dispose();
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
                    const SizedBox(height: 10),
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

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Text('Pharmacy Sales',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next Field, Tab = Next, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.save_alt_outlined, size: 18),
          label: const Text('Save & Print'),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.list_alt_outlined, size: 18),
          label: const Text('Sales List'),
        ),
      ],
    );
  }

  Widget _body() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 1200;
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  _patientCard(),
                  const SizedBox(height: 12),
                  _itemsCard(),
                ],
              ),
            ),
            SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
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
            Text('Patient Details', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('P. ID', _pidCtrl, width: 170, hint: 'Search patient...'),
                _input('Invoice', _invoiceCtrl, width: 150),
                _dateField(_dateCtrl, width: 150),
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

  Widget _itemsCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Text('Items', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                const Spacer(),
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _itemSearchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Search item code or name...',
                      isDense: true,
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Item'),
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
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Price')),
                DataColumn(label: Text('Discount')),
                DataColumn(label: Text('Total')),
                DataColumn(label: SizedBox()),
              ],
              rows: _items.map((r) {
                final total = (r['qty'] as int) * (r['price'] as double) - (r['discount'] as int);
                return DataRow(
                  cells: [
                    DataCell(Text(r['code'])),
                    DataCell(Text(r['name'])),
                    DataCell(Text(r['qty'].toString())),
                    DataCell(Text(r['price'].toStringAsFixed(2))),
                    DataCell(Text(r['discount'].toString())),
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
            child: Text('Recent Sales', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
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
                  subtitle: Text('${r['pid']} · ${r['date']}'),
                  trailing: Text(r['amount'].toString(), style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    final subtotal = _items.fold<double>(0, (p, e) => p + (e['qty'] as int) * (e['price'] as double) - (e['discount'] as int));
    final vat = subtotal * 0.05;
    final total = subtotal + vat;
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
            _summaryRow('Subtotal', subtotal),
            _summaryRow('VAT (5%)', vat),
            _summaryRow('Discount', 0),
            const Divider(height: 18),
            _summaryRow('Total', total, highlight: true),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(labelText: 'Paid Amount', isDense: true, hintText: '0'),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(labelText: 'Due Amount', isDense: true, hintText: '0'),
              readOnly: true,
            ),
            const SizedBox(height: 12),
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

  Widget _summaryRow(String label, double value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          Text(
            value.toStringAsFixed(2),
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



