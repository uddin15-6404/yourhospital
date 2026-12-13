import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class PharmacyStockInScreen extends StatefulWidget {
  const PharmacyStockInScreen({super.key});

  @override
  State<PharmacyStockInScreen> createState() => _PharmacyStockInScreenState();
}

class _PharmacyStockInScreenState extends State<PharmacyStockInScreen> {
  final _supplierCtrl = TextEditingController();
  final _invoiceCtrl = TextEditingController();
  final _storeCtrl = TextEditingController(text: 'Pharmacy Store');
  final _dateCtrl = TextEditingController(text: '24-Mar-2026');
  final _noteCtrl = TextEditingController();

  final _itemSearchCtrl = TextEditingController();
  final _batchCtrl = TextEditingController(text: 'B-2601');
  final _qtyCtrl = TextEditingController(text: '10');
  final _priceCtrl = TextEditingController(text: '25');
  final _expCtrl = TextEditingController(text: '31-Dec-2026');

  final _items = <Map<String, dynamic>>[
    {'code': 'MED-001', 'name': 'Paracetamol 500mg', 'batch': 'B-2601', 'qty': 10, 'price': 25, 'exp': '31-Dec-2026'},
    {'code': 'MED-088', 'name': 'Azithromycin 500mg', 'batch': 'B-2580', 'qty': 5, 'price': 45, 'exp': '15-May-2026'},
  ];

  @override
  void dispose() {
    _supplierCtrl.dispose();
    _invoiceCtrl.dispose();
    _storeCtrl.dispose();
    _dateCtrl.dispose();
    _noteCtrl.dispose();
    _itemSearchCtrl.dispose();
    _batchCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _expCtrl.dispose();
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
                    _itemsLayout(),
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
        Text('Pharmacy · Stock In',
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
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.save_alt_outlined, size: 18),
              label: const Text('Save'),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.print_outlined, size: 18),
              label: const Text('Print'),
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
            Text('Stock In Information', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('Supplier', _supplierCtrl, width: 240),
                _input('Invoice No', _invoiceCtrl, width: 160),
                _input('Store', _storeCtrl, width: 180),
                _dateField('Date', _dateCtrl, width: 160),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Remarks', isDense: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemsLayout() {
    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 1200;
      return Flex(
        direction: isWide ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _itemsCard()),
          SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
          Expanded(flex: 2, child: _summaryCard()),
        ],
      );
    });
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
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _input('Batch No', _batchCtrl, width: 140),
                _input('Quantity', _qtyCtrl, width: 120),
                _input('Unit Price', _priceCtrl, width: 120),
                _dateField('Expiry', _expCtrl, width: 160),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Item'),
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
                DataColumn(label: Text('Batch')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Unit Price')),
                DataColumn(label: Text('Expiry')),
                DataColumn(label: Text('Total')),
                DataColumn(label: SizedBox()),
              ],
              rows: _items.map((r) {
                final total = (r['qty'] as int) * (r['price'] as int);
                return DataRow(
                  cells: [
                    DataCell(Text(r['code'])),
                    DataCell(Text(r['name'])),
                    DataCell(Text(r['batch'])),
                    DataCell(Text(r['qty'].toString())),
                    DataCell(Text(r['price'].toString())),
                    DataCell(Text(r['exp'])),
                    DataCell(Text(total.toString())),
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

  Widget _summaryCard() {
    final subtotal = _items.fold<int>(0, (p, e) => p + (e['qty'] as int) * (e['price'] as int));
    final vat = (subtotal * 0.05).round();
    final total = subtotal + vat;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.summarize_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('Payment Summary', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 12),
            _summaryRow('Subtotal', subtotal),
            _summaryRow('VAT (5%)', vat),
            const Divider(height: 18),
            _summaryRow('Total', total, highlight: true),
            const SizedBox(height: 12),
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
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save & Print'),
              ),
            )
          ],
        ),
      ),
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


