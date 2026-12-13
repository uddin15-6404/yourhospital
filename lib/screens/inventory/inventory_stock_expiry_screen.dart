import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class InventoryStockExpiryScreen extends StatefulWidget {
  const InventoryStockExpiryScreen({super.key});

  @override
  State<InventoryStockExpiryScreen> createState() => _InventoryStockExpiryScreenState();
}

class _InventoryStockExpiryScreenState extends State<InventoryStockExpiryScreen> {
  final _searchCtrl = TextEditingController();
  final _storeCtrl = TextEditingController(text: 'Main Store');
  final _dateFromCtrl = TextEditingController(text: '01-Mar-2026');
  final _dateToCtrl = TextEditingController(text: '31-Dec-2026');
  String _status = 'Expiring Soon';

  final _items = <Map<String, dynamic>>[
    {'code': 'MED-144', 'name': 'Ceftriaxone 1g', 'batch': 'B-2599', 'qty': 60, 'store': 'Main', 'exp': '30-Nov-2026', 'days': 251},
    {'code': 'MED-001', 'name': 'Paracetamol 500mg', 'batch': 'B-2601', 'qty': 120, 'store': 'Main', 'exp': '31-Dec-2026', 'days': 282},
    {'code': 'SUP-022', 'name': 'Surgical Gloves (M)', 'batch': 'B-2590', 'qty': 540, 'store': 'OT', 'exp': '15-Jan-2027', 'days': 297},
    {'code': 'MED-088', 'name': 'Azithromycin 500mg', 'batch': 'B-2580', 'qty': 20, 'store': 'Main', 'exp': '15-May-2026', 'days': 52},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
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
        Text('Inventory · Stock Expiry',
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
                Text('Filter', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                const Spacer(),
                Text('Expiry Range', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.secondary)),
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
                _input('Search name / code / batch', _searchCtrl, width: 260),
                _input('Store', _storeCtrl, width: 180),
                _dropdown(
                  label: 'Status',
                  value: _status,
                  items: const ['Expiring Soon', 'Expired', 'All'],
                  onChanged: (v) => setState(() => _status = v ?? 'Expiring Soon'),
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
                      _storeCtrl.clear();
                      setState(() => _status = 'Expiring Soon');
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
            child: Text('Expiry Monitor', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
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
                DataColumn(label: Text('Batch')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Store')),
                DataColumn(label: Text('Expiry')),
                DataColumn(label: Text('Days Left')),
                DataColumn(label: Text('Status')),
                DataColumn(label: SizedBox()),
              ],
              rows: _items.map((r) {
                final status = _statusFor(r);
                return DataRow(
                  cells: [
                    DataCell(Text(r['code'])),
                    DataCell(Text(r['name'], style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
                    DataCell(Text(r['batch'])),
                    DataCell(Text(r['qty'].toString())),
                    DataCell(Text(r['store'])),
                    DataCell(Text(r['exp'])),
                    DataCell(Text(r['days'].toString())),
                    DataCell(_statusChip(status)),
                    DataCell(Row(
                      children: [
                        IconButton(onPressed: () {}, icon: const Icon(Icons.print_outlined), tooltip: 'Print label'),
                        IconButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.inventoryStockOut),
                            icon: const Icon(Icons.upload_outlined), tooltip: 'Move out'),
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
    final days = r['days'] as int;
    if (days < 0) return 'Expired';
    if (days < 90) return 'Expiring Soon';
    return 'Good';
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status) {
      case 'Expiring Soon':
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


