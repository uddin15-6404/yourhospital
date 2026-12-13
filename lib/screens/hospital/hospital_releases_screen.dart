import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class HospitalReleasesScreen extends StatefulWidget {
  const HospitalReleasesScreen({super.key});

  @override
  State<HospitalReleasesScreen> createState() => _HospitalReleasesScreenState();
}

class _HospitalReleasesScreenState extends State<HospitalReleasesScreen> {
  final _admissionSearchCtrl = TextEditingController();
  final _serviceSearchCtrl = TextEditingController();

  // stub patient/admission info
  String patientName = 'Jane Doe';
  String patientPhone = '01711-000000';
  String admissionDate = '24/03/2026';
  String currentBed = 'B-12';
  String currentBedType = 'General';
  String guardian = 'Mr. Rahim';
  String guardianRelation = 'Father';

  final List<_ServiceRow> _selectedServices = [
    _ServiceRow(code: 'SV-201', name: 'Nursing Charge', amount: 500, qty: 1, discount: 0),
  ];

  final List<_ServiceRow> _procedures = [
    _ServiceRow(code: 'SV-101', name: 'Admission Fee', amount: 300, qty: 1, discount: 0),
    _ServiceRow(code: '5200', name: 'Pharmacy Due', amount: 0, qty: 1, discount: 0, virtualFlag: true),
    _ServiceRow(code: '5300', name: 'Diagnostics Due', amount: 0, qty: 1, discount: 0, virtualFlag: true),
  ];

  final _searchAdmissions = List.generate(
    4,
    (i) => {
      'admission': 'ADM-2601$i',
      'patient': 'Patient $i',
      'pid': 'P-2601$i',
      'phone': '01711-000$i',
      'currentBed': 'B-$i',
      'currentType': i.isEven ? 'General' : 'Private',
    },
  );

  final _searchServices = List.generate(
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
    _serviceSearchCtrl.dispose();
    super.dispose();
  }

  num get _selectedTotal =>
      _selectedServices.fold<num>(0, (sum, s) => sum + (s.amount * s.qty - s.discount));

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
                    Text('Patient Releases',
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
                                      _selectedServicesCard(),
                                      const SizedBox(height: 12),
                                      _proceduresCard(),
                                      const SizedBox(height: 12),
                                      _actionButtons(),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                              Expanded(
                                flex: 2,
                                child: _searchResultsCard(),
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
                      _readOnly('Patient Name', patientName),
                      _readOnly('Contact', patientPhone),
                      _readOnly('Admission Date', admissionDate),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      _readOnly('Current Bed', currentBed),
                      _readOnly('Bed Type', currentBedType),
                      _readOnly('C / O', guardian),
                      _readOnly('C / O Relation', guardianRelation),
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

  Widget _selectedServicesCard() {
    if (_selectedServices.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text('New Procedures to Add', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.primary)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Service Code')),
                DataColumn(label: Text('Service Name')),
                DataColumn(label: Text('Amount')),
                DataColumn(label: Text('Quantity')),
                DataColumn(label: Text('Total')),
                DataColumn(label: Text('Discount')),
                DataColumn(label: SizedBox()),
              ],
              rows: _selectedServices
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
                        DataCell(_discountField(entry.key)),
                        DataCell(IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => setState(() => _selectedServices.removeAt(entry.key)),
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
                Text('৳${_selectedTotal.toStringAsFixed(0)}',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, color: AppColors.dark)),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _proceduresCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Text('Procedures', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
                const Spacer(),
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _serviceSearchCtrl,
                    decoration: const InputDecoration(hintText: 'Search service code or name...', isDense: true),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Code')),
                DataColumn(label: Text('Service Name')),
                DataColumn(label: Text('Amount')),
                DataColumn(label: Text('Quantity')),
                DataColumn(label: Text('Total')),
              ],
              rows: _procedures
                  .map(
                    (p) => DataRow(
                      color: WidgetStateProperty.resolveWith(
                        (states) => p.virtualFlag ? Colors.amber.shade50 : null,
                      ),
                      cells: [
                        DataCell(Text(p.code)),
                        DataCell(Text(p.name)),
                        DataCell(_procedureAmountField(p)),
                        DataCell(_procedureQtyField(p)),
                        DataCell(Text('৳${(p.amount * p.qty).toStringAsFixed(0)}')),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
          if (_procedures.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.search, color: Colors.grey.shade500, size: 36),
                    Text('Select an admission to view procedures', style: GoogleFonts.manrope(color: Colors.grey.shade700)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _actionButtons() {
    final canSave = _procedures.isNotEmpty;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade500),
          onPressed: () {},
          icon: const Icon(Icons.close),
          label: const Text('Cancel'),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          onPressed: canSave ? () {} : null,
          icon: const Icon(Icons.save),
          label: const Text('Save'),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
          onPressed: canSave ? () {} : null,
          icon: const Icon(Icons.print),
          label: const Text('Save & Print'),
        ),
      ],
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
                ..._searchAdmissions.map((r) => ListTile(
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
                ..._searchServices.map((s) => ListTile(
                      dense: true,
                      onTap: () {
                        final amount = (s['amount'] as num).toDouble();
                        setState(() {
                          _selectedServices.add(
                            _ServiceRow(code: s['code'] as String, name: s['name'] as String, amount: amount, qty: 1, discount: 0),
                          );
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

  Widget _readOnly(String label, String value) {
    return _rowInput(label, TextEditingController(text: value), readOnly: true);
  }

  Widget _amountField(int index) {
    return SizedBox(
      width: 90,
      child: TextField(
        controller: TextEditingController(text: _selectedServices[index].amount.toStringAsFixed(0)),
        keyboardType: TextInputType.number,
        onChanged: (v) {
          final val = double.tryParse(v) ?? _selectedServices[index].amount;
          setState(() => _selectedServices[index] = _selectedServices[index].copyWith(amount: val));
        },
        decoration: const InputDecoration(isDense: true),
      ),
    );
  }

  Widget _qtyField(int index) {
    return SizedBox(
      width: 70,
      child: TextField(
        controller: TextEditingController(text: _selectedServices[index].qty.toString()),
        keyboardType: TextInputType.number,
        onChanged: (v) {
          final val = int.tryParse(v) ?? _selectedServices[index].qty;
          setState(() => _selectedServices[index] = _selectedServices[index].copyWith(qty: val));
        },
        decoration: const InputDecoration(isDense: true),
      ),
    );
  }

  Widget _discountField(int index) {
    return SizedBox(
      width: 80,
      child: TextField(
        controller: TextEditingController(text: _selectedServices[index].discount.toStringAsFixed(0)),
        keyboardType: TextInputType.number,
        onChanged: (v) {
          final val = double.tryParse(v) ?? _selectedServices[index].discount;
          setState(() => _selectedServices[index] = _selectedServices[index].copyWith(discount: val));
        },
        decoration: const InputDecoration(isDense: true),
      ),
    );
  }

  Widget _procedureAmountField(_ServiceRow p) {
    final isReadOnly = p.code == '5200' || p.code == '5300';
    return SizedBox(
      width: 80,
      child: TextField(
        controller: TextEditingController(text: p.amount.toStringAsFixed(0)),
        readOnly: isReadOnly,
        decoration: InputDecoration(isDense: true, fillColor: isReadOnly ? Colors.grey.shade200 : null, filled: isReadOnly),
      ),
    );
  }

  Widget _procedureQtyField(_ServiceRow p) {
    final isReadOnly = p.code == '5200' || p.code == '5300';
    return SizedBox(
      width: 60,
      child: TextField(
        controller: TextEditingController(text: p.qty.toString()),
        readOnly: isReadOnly,
        decoration: InputDecoration(isDense: true, fillColor: isReadOnly ? Colors.grey.shade200 : null, filled: isReadOnly),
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
    this.discount = 0,
    this.virtualFlag = false,
  });

  final String code;
  final String name;
  final double amount;
  final int qty;
  final double discount;
  final bool virtualFlag;

  _ServiceRow copyWith({double? amount, int? qty, double? discount}) => _ServiceRow(
        code: code,
        name: name,
        amount: amount ?? this.amount,
        qty: qty ?? this.qty,
        discount: discount ?? this.discount,
        virtualFlag: virtualFlag,
      );
}


