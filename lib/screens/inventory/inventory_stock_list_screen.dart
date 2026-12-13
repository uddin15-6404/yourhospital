import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class InventoryStockListScreen extends StatefulWidget {
  const InventoryStockListScreen({super.key});

  @override
  State<InventoryStockListScreen> createState() => _InventoryStockListScreenState();
}

class _InventoryStockListScreenState extends State<InventoryStockListScreen> {
  final _searchCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _storeCtrl = TextEditingController(text: 'Main Store');
  final _dateFromCtrl = TextEditingController(text: '01-Mar-2026');
  final _dateToCtrl = TextEditingController(text: '24-Mar-2026');
  String _status = 'All';

  final _stocks = <Map<String, dynamic>>[
    {
      'code': 'MED-001',
      'name': 'Paracetamol 500mg',
      'cat': 'Medicine',
      'qty': 120,
      'store': 'Main',
      'batch': 'B-2601',
      'exp': '31-Dec-2026',
      'purchase': 2.5,
      'sale': 4.0
    },
    {
      'code': 'MED-144',
      'name': 'Ceftriaxone 1g',
      'cat': 'Injection',
      'qty': 60,
      'store': 'Main',
      'batch': 'B-2599',
      'exp': '30-Nov-2026',
      'purchase': 12.0,
      'sale': 16.0
    },
    {
      'code': 'SUP-022',
      'name': 'Surgical Gloves (M)',
      'cat': 'Consumable',
      'qty': 540,
      'store': 'OT',
      'batch': 'B-2590',
      'exp': '15-Jan-2027',
      'purchase': 0.20,
      'sale': 0.40
    },
    {
      'code': 'EQ-011',
      'name': 'BP Machine',
      'cat': 'Equipment',
      'qty': 8,
      'store': 'Store-2',
      'batch': 'N/A',
      'exp': 'N/A',
      'purchase': 45.0,
      'sale': 60.0
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _categoryCtrl.dispose();
    _storeCtrl.dispose();
    _dateFromCtrl.dispose();
    _dateToCtrl.dispose();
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
                    _filtersCard(),
                    const SizedBox(height: 12),
                    _tableCard(),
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
        Text('Inventory · Stock List',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next, Tab = Next Field, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        Wrap(
          spacing: 8,
          children: [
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
            OutlinedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.inventoryStockDamage),
              child: const Text('Stock Damage'),
            ),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download_outlined, size: 18),
              label: const Text('Export'),
            ),
          ],
        )
      ],
    );
  }

  Widget _filtersCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Search / Filter', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                const Spacer(),
                Text('Date Range', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.secondary)),
                const SizedBox(width: 8),
                SizedBox(width: 140, child: _dateField(_dateFromCtrl)),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('to')),
                SizedBox(width: 140, child: _dateField(_dateToCtrl)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('Search name / code', _searchCtrl, width: 240),
                _input('Category', _categoryCtrl, width: 180),
                _input('Store', _storeCtrl, width: 160),
                _dropdown(
                  label: 'Status',
                  value: _status,
                  items: const ['All', 'Available', 'Low Stock', 'Expired'],
                  onChanged: (v) => setState(() => _status = v ?? 'All'),
                  width: 170,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      _searchCtrl.clear();
                      _categoryCtrl.clear();
                      _storeCtrl.clear();
                      setState(() => _status = 'All');
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Reset'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.search, size: 18),
                    label: const Text('Search'),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _tableCard() {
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
            child: Text('Stock List', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 44,
              dataRowMinHeight: 48,
              dataRowMaxHeight: 48,
              columns: const [
                DataColumn(label: Text('Code')),
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Store')),
                DataColumn(label: Text('Batch')),
                DataColumn(label: Text('Expiry')),
                DataColumn(label: Text('Purchase')),
                DataColumn(label: Text('Sale')),
                DataColumn(label: Text('Stock Value')),
                DataColumn(label: Text('Status')),
                DataColumn(label: SizedBox()),
              ],
              rows: _stocks.map((r) {
                final status = _statusFor(r);
                final value = (r['qty'] as int) * (r['purchase'] as double);
                return DataRow(
                  cells: [
                    DataCell(Text(r['code'])),
                    DataCell(Text(r['name'], style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
                    DataCell(Text(r['cat'])),
                    DataCell(Text(r['qty'].toString())),
                    DataCell(Text(r['store'])),
                    DataCell(Text(r['batch'])),
                    DataCell(Text(r['exp'])),
                    DataCell(Text(r['purchase'].toStringAsFixed(2))),
                    DataCell(Text(r['sale'].toStringAsFixed(2))),
                    DataCell(Text(value.toStringAsFixed(2))),
                    DataCell(_statusChip(status)),
                    DataCell(Row(
                      children: [
                        IconButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.inventoryStockIn),
                            icon: const Icon(Icons.add_shopping_cart_outlined), tooltip: 'Stock in'),
                        IconButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.inventoryStockOut),
                            icon: const Icon(Icons.upload_outlined), tooltip: 'Stock out'),
                        IconButton(onPressed: () {}, icon: const Icon(Icons.history_outlined), tooltip: 'Ledger'),
                      ],
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _statusFor(Map<String, dynamic> r) {
    if (r['exp'] == 'N/A') return 'Available';
    if (r['exp'].toString().contains('2025')) return 'Expired';
    if ((r['qty'] as int) < 15) return 'Low Stock';
    return 'Available';
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status) {
      case 'Low Stock':
        color = AppColors.warning;
        break;
      case 'Expired':
        color = AppColors.danger;
        break;
      default:
        color = AppColors.success;
    }
    return Chip(
      label: Text(status, style: GoogleFonts.manrope(color: Colors.white, fontWeight: FontWeight.w700)),
      backgroundColor: color,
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

  Widget _dateField(TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      readOnly: true,
      decoration: const InputDecoration(
        isDense: true,
        suffixIcon: Icon(Icons.calendar_month_outlined, size: 18),
      ),
    );
  }
}


