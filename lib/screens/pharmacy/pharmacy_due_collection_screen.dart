import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class PharmacyDueCollectionScreen extends StatefulWidget {
  const PharmacyDueCollectionScreen({super.key});

  @override
  State<PharmacyDueCollectionScreen> createState() => _PharmacyDueCollectionScreenState();
}

class _PharmacyDueCollectionScreenState extends State<PharmacyDueCollectionScreen> {
  final _searchCtrl = TextEditingController();
  final _invoiceCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dateFromCtrl = TextEditingController(text: '01-Mar-2026');
  final _dateToCtrl = TextEditingController(text: '24-Mar-2026');
  String _status = 'All';
  int _selectedIndex = 0;

  final _dues = <Map<String, dynamic>>[
    {'invoice': 'PS-260401', 'pid': 'P-260101-001', 'name': 'Ariyan Abbas', 'phone': '01742 184 2985', 'date': '24-Mar-2026', 'due': 450},
    {'invoice': 'PS-260398', 'pid': 'P-260118-262', 'name': 'Abbas Uddin Samir', 'phone': '01742 145 845', 'date': '22-Mar-2026', 'due': 320},
    {'invoice': 'PS-260395', 'pid': 'P-260111-260', 'name': 'Rubina', 'phone': 'N/A', 'date': '21-Mar-2026', 'due': 180},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _invoiceCtrl.dispose();
    _phoneCtrl.dispose();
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
                    _contentLayout(),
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
        Text('Pharmacy Due Collection',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next Field, Tab = Next, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        OutlinedButton(
          onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.pharmacySales),
          child: const Text('Sales'),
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
                _input('Patient / PID / Name', _searchCtrl, width: 240),
                _input('Invoice No', _invoiceCtrl, width: 150),
                _input('Phone', _phoneCtrl, width: 170),
                _dropdown(
                  label: 'Status',
                  value: _status,
                  items: const ['All', 'Paid', 'Due'],
                  onChanged: (v) => setState(() => _status = v ?? 'All'),
                  width: 140,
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
                      _invoiceCtrl.clear();
                      _phoneCtrl.clear();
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

  Widget _contentLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 1100;
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: _tableCard()),
            SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
            Expanded(flex: 2, child: _paymentCard()),
          ],
        );
      },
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
            child: Text('Due List', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 44,
              dataRowMinHeight: 48,
              dataRowMaxHeight: 48,
              columns: const [
                DataColumn(label: Text('Invoice')),
                DataColumn(label: Text('Patient')),
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Due Amount')),
                DataColumn(label: Text('Status')),
                DataColumn(label: SizedBox()),
              ],
              rows: List.generate(_dues.length, (index) {
                final r = _dues[index];
                return DataRow(
                  selected: _selectedIndex == index,
                  onSelectChanged: (_) => setState(() => _selectedIndex = index),
                  cells: [
                    DataCell(Text(r['invoice'])),
                    DataCell(Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(r['name'], style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                        Text('${r['pid']} · ${r['phone']}', style: GoogleFonts.manrope(color: AppColors.secondary, fontSize: 12)),
                      ],
                    )),
                    DataCell(Text(r['date'])),
                    DataCell(Text(r['due'].toString())),
                    DataCell(_statusChip('Due')),
                    DataCell(Row(
                      children: [
                        IconButton(onPressed: () {}, icon: const Icon(Icons.visibility_outlined), tooltip: 'View'),
                        IconButton(onPressed: () {}, icon: const Icon(Icons.print_outlined), tooltip: 'Print'),
                      ],
                    )),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    final r = _dues[_selectedIndex];
    final totalDue = r['due'] as int;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.payments_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('Collect Payment', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 12),
            _infoRow('Invoice', r['invoice']),
            _infoRow('Patient', '${r['name']} (${r['pid']})'),
            _infoRow('Phone', r['phone']),
            _infoRow('Date', r['date']),
            const Divider(height: 18),
            _summaryRow('Due Amount', totalDue, highlight: true),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(labelText: 'Pay Amount', isDense: true, hintText: '0'),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(labelText: 'Payment Method', isDense: true, hintText: 'Cash/Bank'),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(labelText: 'Remarks', isDense: true),
              maxLines: 2,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.save_alt_outlined),
                label: const Text('Save Payment'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: AppColors.secondary))),
          Expanded(child: Text(value, style: GoogleFonts.manrope(fontWeight: FontWeight.w800))),
        ],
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

  Widget _statusChip(String status) {
    Color color = AppColors.warning;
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


