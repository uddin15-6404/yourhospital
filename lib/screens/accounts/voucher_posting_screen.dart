import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class VoucherPostingScreen extends StatefulWidget {
  const VoucherPostingScreen({super.key});

  @override
  State<VoucherPostingScreen> createState() => _VoucherPostingScreenState();
}

class _VoucherPostingScreenState extends State<VoucherPostingScreen> {
  final _voucherNoCtrl = TextEditingController(text: 'V-260401');
  final _dateCtrl = TextEditingController(text: '24-Mar-2026');
  final _typeCtrl = TextEditingController(text: 'Journal');
  final _accountCtrl = TextEditingController();
  final _amountCtrl = TextEditingController(text: '500');
  final _narrationCtrl = TextEditingController();

  final _searchCtrl = TextEditingController();
  final _dateFromCtrl = TextEditingController(text: '01-Mar-2026');
  final _dateToCtrl = TextEditingController(text: '24-Mar-2026');
  String _filterType = 'All';

  int _selectedIndex = 0;

  final _vouchers = <Map<String, dynamic>>[
    {'no': 'V-260401', 'date': '24-Mar-2026', 'type': 'Journal', 'head': 'Inventory Purchase', 'debit': 500, 'credit': 0, 'posted': true},
    {'no': 'V-260398', 'date': '22-Mar-2026', 'type': 'Debit', 'head': 'Cash', 'debit': 1200, 'credit': 0, 'posted': true},
    {'no': 'V-260395', 'date': '21-Mar-2026', 'type': 'Credit', 'head': 'Sales Revenue', 'debit': 0, 'credit': 950, 'posted': false},
  ];

  @override
  void dispose() {
    _voucherNoCtrl.dispose();
    _dateCtrl.dispose();
    _typeCtrl.dispose();
    _accountCtrl.dispose();
    _amountCtrl.dispose();
    _narrationCtrl.dispose();
    _searchCtrl.dispose();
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
                    _header(),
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

  Widget _header() {
    return Row(
      children: [
        Text('Accounts · Voucher Posting',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next Field, Tab = Next, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          label: const Text('Export'),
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
                _input('Voucher No / Account', _searchCtrl, width: 240),
                _dropdown(
                  label: 'Type',
                  value: _filterType,
                  items: const ['All', 'Debit', 'Credit', 'Journal'],
                  onChanged: (v) => setState(() => _filterType = v ?? 'All'),
                  width: 150,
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
                      setState(() => _filterType = 'All');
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
        final isWide = constraints.maxWidth > 1200;
        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: _tableCard()),
            SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
            Expanded(flex: 2, child: _entryCard()),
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
            child: Text('Voucher List', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 44,
              dataRowMinHeight: 48,
              dataRowMaxHeight: 48,
              columns: const [
                DataColumn(label: Text('Voucher No')),
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('Type')),
                DataColumn(label: Text('Account Head')),
                DataColumn(label: Text('Debit')),
                DataColumn(label: Text('Credit')),
                DataColumn(label: Text('Status')),
                DataColumn(label: SizedBox()),
              ],
              rows: List.generate(_vouchers.length, (index) {
                final r = _vouchers[index];
                return DataRow(
                  selected: _selectedIndex == index,
                  onSelectChanged: (_) => setState(() => _selectedIndex = index),
                  cells: [
                    DataCell(Text(r['no'])),
                    DataCell(Text(r['date'])),
                    DataCell(Text(r['type'])),
                    DataCell(Text(r['head'])),
                    DataCell(Text(r['debit'].toString())),
                    DataCell(Text(r['credit'].toString())),
                    DataCell(_statusChip(r['posted'] ? 'Posted' : 'Pending')),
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

  Widget _entryCard() {
    final totalDebit = _vouchers.fold<int>(0, (p, e) => p + (e['debit'] as int));
    final totalCredit = _vouchers.fold<int>(0, (p, e) => p + (e['credit'] as int));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.receipt_long_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('Voucher Entry', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.copy_outlined, size: 18),
                  label: const Text('Copy From Selected'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('Voucher No', _voucherNoCtrl, width: 150),
                _dateField(_dateCtrl, width: 150),
                _dropdown(
                  label: 'Type',
                  value: _typeCtrl.text,
                  items: const ['Debit', 'Credit', 'Journal'],
                  onChanged: (v) => setState(() => _typeCtrl.text = v ?? 'Journal'),
                  width: 160,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _input('Account Head', _accountCtrl, hint: 'Search account...', width: double.infinity),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _input('Amount', _amountCtrl, width: 160),
                _input('Narration', _narrationCtrl, width: 320),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Line'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text('Totals', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('Debit: $totalDebit', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.success)),
                  const SizedBox(width: 16),
                  Text('Credit: $totalCredit', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.save_outlined),
                label: const Text('Post Voucher'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status) {
      case 'Posted':
        color = AppColors.success;
        break;
      case 'Pending':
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

  Widget _input(String label, TextEditingController ctrl, {double? width, String? hint}) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label, hintText: hint, isDense: true),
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
}


