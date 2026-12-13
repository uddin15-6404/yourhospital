import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class HospitalProcedureEntryScreen extends StatefulWidget {
  const HospitalProcedureEntryScreen({super.key});

  @override
  State<HospitalProcedureEntryScreen> createState() => _HospitalProcedureEntryScreenState();
}

class _HospitalProcedureEntryScreenState extends State<HospitalProcedureEntryScreen> {
  final _admissionSearchCtrl = TextEditingController();
  final _patientNameCtrl = TextEditingController(text: 'Jane Doe');
  final _patientPhoneCtrl = TextEditingController(text: '01711-000000');
  final _admissionDateCtrl = TextEditingController(text: '24/03/2026');
  final _currentBedCtrl = TextEditingController(text: 'B-12');
  final _currentBedTypeCtrl = TextEditingController(text: 'General');
  final _serviceSearchCtrl = TextEditingController();

  final List<_ServiceRow> _services = [
    _ServiceRow(code: 'SV-101', name: 'Nursing Charge', amount: 500, qty: 1),
    _ServiceRow(code: 'SV-205', name: 'Operation Theatre', amount: 1500, qty: 1),
  ];

  final _searchResults = List.generate(
    6,
    (i) => {
      'admission': 'ADM-2601$i',
      'patient': 'Patient $i',
      'pid': 'P-2601$i',
      'phone': '01711-000$i',
      'currentBed': 'B-$i',
      'currentType': i.isEven ? 'General' : 'Private',
    },
  );

  final _serviceResults = List.generate(
    5,
    (i) => {
      'code': 'SV-30$i',
      'name': 'Service ${i + 1}',
      'amount': 400 + i * 100,
    },
  );

  @override
  void dispose() {
    _admissionSearchCtrl.dispose();
    _patientNameCtrl.dispose();
    _patientPhoneCtrl.dispose();
    _admissionDateCtrl.dispose();
    _currentBedCtrl.dispose();
    _currentBedTypeCtrl.dispose();
    _serviceSearchCtrl.dispose();
    super.dispose();
  }

  num get _totalCost => _services.fold<num>(0, (sum, s) => sum + s.amount * s.qty);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      body: SafeArea(
        child: Row(
          children: [
            const SizedBox.shrink(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Procedure Entry',
                        style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 1200;
                          return Flex(
                            direction: isWide ? Axis.horizontal : Axis.vertical,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      _patientCard(),
                                      const SizedBox(height: 12),
                                      _servicesCard(),
                                      const SizedBox(height: 12),
                                      _recordButton(),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  children: [
                                    _searchResultsCard(),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _patientCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patient Details', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _rowInput('Admission No *', _admissionSearchCtrl, hint: 'Search admission...'),
                      _rowInput('Patient Name', _patientNameCtrl, readOnly: true),
                      _rowInput('Contact', _patientPhoneCtrl, readOnly: true),
                      _rowInput('Admission Date', _admissionDateCtrl, readOnly: true),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      _rowInput('Current Bed', _currentBedCtrl, readOnly: true),
                      _rowInput('Bed Type', _currentBedTypeCtrl, readOnly: true),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _servicesCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Text('Hospital Services', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                const Spacer(),
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _serviceSearchCtrl,
                    decoration: const InputDecoration(hintText: 'Search hospital services...', isDense: true),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Code')),
                DataColumn(label: Text('Service Name')),
                DataColumn(label: Text('Amount')),
                DataColumn(label: Text('Quantity')),
                DataColumn(label: Text('Total')),
                DataColumn(label: SizedBox()),
              ],
              rows: _services
                  .asMap()
                  .entries
                  .map(
                    (entry) => DataRow(
                      cells: [
                        DataCell(Text(entry.value.code)),
                        DataCell(Text(entry.value.name)),
                        DataCell(_amountField(entry.key)),
                        DataCell(_qtyField(entry.key)),
                        DataCell(Text('৳${(entry.value.amount * entry.value.qty).toStringAsFixed(0)}')),
                        DataCell(IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => setState(() => _services.removeAt(entry.key)),
                        )),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Total', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                const SizedBox(width: 12),
                SizedBox(
                  width: 140,
                  child: TextField(
                    readOnly: true,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(isDense: true, hintText: _totalCost.toStringAsFixed(0)),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _amountField(int index) {
    return SizedBox(
      width: 90,
      child: TextField(
        controller: TextEditingController(text: _services[index].amount.toStringAsFixed(0)),
        keyboardType: TextInputType.number,
        onChanged: (v) {
          final val = double.tryParse(v) ?? _services[index].amount;
          setState(() => _services[index] = _services[index].copyWith(amount: val));
        },
        decoration: const InputDecoration(isDense: true),
      ),
    );
  }

  Widget _qtyField(int index) {
    return SizedBox(
      width: 70,
      child: TextField(
        controller: TextEditingController(text: _services[index].qty.toString()),
        keyboardType: TextInputType.number,
        onChanged: (v) {
          final val = int.tryParse(v) ?? _services[index].qty;
          setState(() => _services[index] = _services[index].copyWith(qty: val));
        },
        decoration: const InputDecoration(isDense: true),
      ),
    );
  }

  Widget _recordButton() {
    final canSave = _services.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: ElevatedButton.icon(
          onPressed: canSave ? () {} : null,
          icon: const Icon(Icons.save),
          label: const Text('Record Procedure'),
        ),
      ),
    );
  }

  Widget _searchResultsCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text('Search Results', style: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          SizedBox(
            height: 350,
            child: ListView(
              children: [
                ..._searchResults.map((r) => ListTile(
                      dense: true,
                      onTap: () {},
                      title: Text(r['patient']!, style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
                      subtitle: Text('${r['pid']} · ${r['phone']} · Bed: ${r['currentBed']}'),
                      trailing: Chip(
                        label: Text(r['admission']!, style: const TextStyle(color: Colors.white, fontSize: 11)),
                        backgroundColor: AppColors.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )),
                ..._serviceResults.map((s) => ListTile(
                      dense: true,
                      onTap: () {
                        final amount = (s['amount'] as num).toDouble();
                        setState(() {
                          _services.add(_ServiceRow(code: s['code'] as String, name: s['name'] as String, amount: amount, qty: 1));
                        });
                      },
                      title: Text('${s['code']} - ${s['name']}', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
                      trailing: Text('৳${s['amount']}', style: GoogleFonts.manrope(fontWeight: FontWeight.w800, color: Colors.green)),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowInput(String label, TextEditingController ctrl,
      {String? hint, bool readOnly = false, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: ctrl,
              readOnly: readOnly,
              keyboardType: keyboardType,
              decoration: InputDecoration(hintText: hint ?? label, isDense: true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceRow {
  const _ServiceRow({
    required this.code,
    required this.name,
    required this.amount,
    required this.qty,
  });

  final String code;
  final String name;
  final double amount;
  final int qty;

  _ServiceRow copyWith({double? amount, int? qty}) => _ServiceRow(
        code: code,
        name: name,
        amount: amount ?? this.amount,
        qty: qty ?? this.qty,
      );
}


