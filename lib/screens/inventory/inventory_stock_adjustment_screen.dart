import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class InventoryStockAdjustmentScreen extends StatefulWidget {
  const InventoryStockAdjustmentScreen({super.key});

  @override
  State<InventoryStockAdjustmentScreen> createState() => _InventoryStockAdjustmentScreenState();
}

class _InventoryStockAdjustmentScreenState extends State<InventoryStockAdjustmentScreen> {
  final _itemSearchCtrl = TextEditingController();
  final _codeCtrl = TextEditingController(text: 'MED-001');
  final _nameCtrl = TextEditingController(text: 'Paracetamol 500mg');
  final _batchCtrl = TextEditingController(text: 'B-2601');
  final _currentQtyCtrl = TextEditingController(text: '120');
  final _adjustQtyCtrl = TextEditingController(text: '5');
  final _reasonCtrl = TextEditingController(text: 'Damage');
  final _dateCtrl = TextEditingController(text: '24-Mar-2026');
  final _noteCtrl = TextEditingController();
  String _type = 'Decrease';

  final _history = <Map<String, dynamic>>[
    {'date': '24-Mar-2026', 'code': 'MED-001', 'name': 'Paracetamol 500mg', 'batch': 'B-2601', 'type': 'Decrease', 'qty': 5, 'reason': 'Damage'},
    {'date': '22-Mar-2026', 'code': 'SUP-022', 'name': 'Surgical Gloves (M)', 'batch': 'B-2590', 'type': 'Increase', 'qty': 20, 'reason': 'Manual count'},
    {'date': '20-Mar-2026', 'code': 'MED-144', 'name': 'Ceftriaxone 1g', 'batch': 'B-2599', 'type': 'Decrease', 'qty': 2, 'reason': 'Expired'},
  ];

  @override
  void dispose() {
    _itemSearchCtrl.dispose();
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _batchCtrl.dispose();
    _currentQtyCtrl.dispose();
    _adjustQtyCtrl.dispose();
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
        Text('Inventory · Stock Adjustment',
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
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.save_alt_outlined, size: 18),
              label: const Text('Save Adjustment'),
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
                Text('Adjustment Entry', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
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
                _dropdown(
                  label: 'Type',
                  value: _type,
                  items: const ['Increase', 'Decrease'],
                  onChanged: (v) => setState(() => _type = v ?? 'Decrease'),
                  width: 150,
                ),
                _input('Current Qty', _currentQtyCtrl, width: 120, readOnly: true),
                _input('Adjust Qty', _adjustQtyCtrl, width: 120),
                _input('Reason', _reasonCtrl, width: 180),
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
                label: const Text('Add Adjustment'),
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
            child: Text('Adjustment History', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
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
                DataColumn(label: Text('Type')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Reason')),
                DataColumn(label: SizedBox()),
              ],
              rows: _history.map((r) {
                return DataRow(
                  cells: [
                    DataCell(Text(r['date'])),
                    DataCell(Text(r['code'])),
                    DataCell(Text(r['name'], style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
                    DataCell(Text(r['batch'])),
                    DataCell(_typeChip(r['type'])),
                    DataCell(Text(r['qty'].toString())),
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

  Widget _typeChip(String type) {
    final color = type == 'Increase' ? AppColors.success : AppColors.danger;
    return Chip(
      label: Text(type, style: GoogleFonts.manrope(color: Colors.white, fontWeight: FontWeight.w700)),
      backgroundColor: color,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
  }

  Widget _input(String label, TextEditingController ctrl, {double? width, bool readOnly = false}) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctrl,
        readOnly: readOnly,
        decoration: InputDecoration(labelText: label, isDense: true),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    double? width,
  }) {
    return SizedBox(
      width: width,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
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


