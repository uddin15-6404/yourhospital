import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class InventoryStockDamageScreen extends StatefulWidget {
  const InventoryStockDamageScreen({super.key});

  @override
  State<InventoryStockDamageScreen> createState() => _InventoryStockDamageScreenState();
}

class _InventoryStockDamageScreenState extends State<InventoryStockDamageScreen> {
  final _itemSearchCtrl = TextEditingController();
  final _codeCtrl = TextEditingController(text: 'MED-001');
  final _nameCtrl = TextEditingController(text: 'Paracetamol 500mg');
  final _batchCtrl = TextEditingController(text: 'B-2601');
  final _qtyCtrl = TextEditingController(text: '3');
  final _storeCtrl = TextEditingController(text: 'Main Store');
  final _reasonCtrl = TextEditingController(text: 'Broken seal');
  final _dateCtrl = TextEditingController(text: '24-Mar-2026');
  final _noteCtrl = TextEditingController();

  final _records = <Map<String, dynamic>>[
    {'date': '24-Mar-2026', 'code': 'MED-001', 'name': 'Paracetamol 500mg', 'batch': 'B-2601', 'qty': 3, 'store': 'Main', 'reason': 'Broken seal'},
    {'date': '22-Mar-2026', 'code': 'MED-144', 'name': 'Ceftriaxone 1g', 'batch': 'B-2599', 'qty': 2, 'store': 'Main', 'reason': 'Expired'},
    {'date': '20-Mar-2026', 'code': 'SUP-022', 'name': 'Surgical Gloves (M)', 'batch': 'B-2590', 'qty': 10, 'store': 'OT', 'reason': 'Torn packs'},
  ];

  @override
  void dispose() {
    _itemSearchCtrl.dispose();
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _batchCtrl.dispose();
    _qtyCtrl.dispose();
    _storeCtrl.dispose();
    _reasonCtrl.dispose();
    _dateCtrl.dispose();
    _noteCtrl.dispose();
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
                    _formCard(),
                    const SizedBox(height: 12),
                    _historyCard(),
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
        Text('Inventory · Stock Damage',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next, Tab = Next Field, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.inventory),
              child: const Text('Stock List'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.inventoryStockIn),
              child: const Text('Stock In'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.inventoryStockOut),
              child: const Text('Stock Out'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.inventoryStockAdjustment),
              child: const Text('Stock Adjustment'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.inventoryStockExpiry),
              child: const Text('Stock Expiry'),
            ),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.save_alt_outlined, size: 18),
              label: const Text('Save'),
            ),
          ],
        )
      ],
    );
  }

  Widget _formCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Damage Entry', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                const Spacer(),
                SizedBox(
                  width: 280,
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
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('Item Code', _codeCtrl, width: 150),
                _input('Item Name', _nameCtrl, width: 240),
                _input('Batch No', _batchCtrl, width: 140),
                _input('Quantity', _qtyCtrl, width: 120),
                _input('Store', _storeCtrl, width: 160),
                _input('Reason', _reasonCtrl, width: 200),
                _dateField('Date', _dateCtrl, width: 150),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Remarks', isDense: true),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.playlist_add_check_outlined, size: 18),
                label: const Text('Add Damage'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _historyCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text('Damage History', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 44,
              dataRowMinHeight: 48,
              dataRowMaxHeight: 48,
              columns: const [
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Code')),
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Batch')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Store')),
                DataColumn(label: Text('Reason')),
                DataColumn(label: SizedBox()),
              ],
              rows: _records.map((r) {
                return DataRow(
                  cells: [
                    DataCell(Text(r['date'])),
                    DataCell(Text(r['code'])),
                    DataCell(Text(r['name'], style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
                    DataCell(Text(r['batch'])),
                    DataCell(Text(r['qty'].toString())),
                    DataCell(Text(r['store'])),
                    DataCell(Text(r['reason'])),
                    const DataCell(Icon(Icons.delete_outline, color: Colors.red)),
                  ],
                );
              }).toList(),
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


