import 'package:flutter/material.dart';

import '../../routes/routes.dart';
import '../../widgets/patient_search_input_field.dart';
import 'hospital_invoice_style.dart';
import 'hospital_sample_beds.dart';
import 'hospital_services.dart';
import 'hospital_top_nav.dart';

class HospitalReleasesScreen extends StatefulWidget {
  const HospitalReleasesScreen({super.key});

  @override
  State<HospitalReleasesScreen> createState() => _HospitalReleasesScreenState();
}

class _BillRow {
  _BillRow({
    required this.id,
    required this.name,
    this.charge = 0,
    this.qty = 1,
    this.added = false,
    this.locked = false,
  });

  final String id;
  final String name;
  double charge;
  int qty;
  double discount = 0;

  /// Added on this page, so it can be removed again.
  final bool added;

  /// Comes from another department and cannot be edited here.
  final bool locked;

  double get total => charge * qty;
}

class _HospitalReleasesScreenState extends State<HospitalReleasesScreen> {
  static const double _admissionFee = 300;
  static const _minRows = 11;
  static const _columns = {
    0: FlexColumnWidth(1.2),
    1: FlexColumnWidth(3.8),
    2: FlexColumnWidth(1.3),
    3: FlexColumnWidth(0.9),
    4: FlexColumnWidth(1.3),
    5: FlexColumnWidth(1.3),
    6: FlexColumnWidth(0.6),
  };

  final _admissionCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _guardianCtrl = TextEditingController();
  final _relationCtrl = TextEditingController();
  final _paidCtrl = TextEditingController();
  final _admissionNode = FocusNode();
  final _searchNode = FocusNode();
  final _nameNode = FocusNode();

  SampleAdmission? _admission;
  final List<_BillRow> _rows = [];

  @override
  void dispose() {
    for (final c in [
      _admissionCtrl,
      _searchCtrl,
      _nameCtrl,
      _guardianCtrl,
      _relationCtrl,
      _paidCtrl,
    ]) {
      c.dispose();
    }
    _admissionNode.dispose();
    _searchNode.dispose();
    _nameNode.dispose();
    super.dispose();
  }

  // ---- Calculations -------------------------------------------------------

  double get _total => _rows.fold(0, (sum, r) => sum + r.total);
  double get _discount =>
      _rows.fold(0, (sum, r) => sum + r.discount.clamp(0, r.total));
  double get _payable => _total - _discount;
  double get _advance =>
      _admission?.advances.fold<double>(0, (sum, a) => sum + a.$4) ?? 0;
  double get _paid => double.tryParse(_paidCtrl.text) ?? 0;

  /// Positive: still to pay. Negative: to give back.
  double get _balance => _payable - _advance - _paid;

  String _money(double value) => value.toStringAsFixed(0);

  // ---- Actions ------------------------------------------------------------

  void _selectAdmission(int index) {
    final admission = sampleAdmissions[index];
    setState(() {
      _admission = admission;
      _admissionCtrl.text = admission.number;
      _paidCtrl.clear();
      _rows
        ..clear()
        ..addAll([
          _BillRow(id: 'SV-001', name: 'Admission Fee', charge: _admissionFee),
          _BillRow(
            id: admission.bed.number,
            name: 'Bed Charge (${admission.bed.type}, per day)',
            charge: admission.bed.charge,
            qty: admission.daysStayed,
          ),
          _BillRow(id: '5200', name: 'Pharmacy Due', locked: true),
          _BillRow(id: '5300', name: 'Diagnostics Due', locked: true),
        ]);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchNode.requestFocus();
    });
  }

  void _addService(int index) {
    final (name, _, id, _, _) = sampleServices[index];
    setState(() {
      _searchCtrl.clear();
      // Picking the same service again raises its quantity.
      final existing = _rows.where((r) => r.added && r.id == id);
      if (existing.isEmpty) {
        _rows.add(
          _BillRow(
            id: id,
            name: name,
            charge: sampleServiceCharges[id] ?? 0,
            added: true,
          ),
        );
      } else {
        existing.first.qty++;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchNode.requestFocus();
    });
  }

  void _addManualService(String text) {
    final name = text.trim();
    if (name.isEmpty) return;
    setState(() {
      _rows.add(_BillRow(id: '', name: name, added: true));
      _nameCtrl.clear();
    });
    _nameNode.requestFocus();
  }

  void _showMessage(String text, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  bool _validate() {
    if (_admission != null) return true;
    _showMessage('Please select a patient', Colors.red.shade700);
    return false;
  }

  // TODO: save and print through the backend once the release API exists.
  void _saveAndPrint() {
    if (!_validate()) return;
    _showMessage(
      'Design preview only, nothing was saved or printed.',
      invoiceBlue,
    );
  }

  void _saveAndContinue() {
    if (!_validate()) return;
    _showMessage(
      'Design preview only, nothing was saved.',
      const Color(0xFF10B981),
    );
    setState(() {
      _admission = null;
      _rows.clear();
      for (final c in [
        _admissionCtrl,
        _searchCtrl,
        _nameCtrl,
        _guardianCtrl,
        _relationCtrl,
        _paidCtrl,
      ]) {
        c.clear();
      }
    });
    _admissionNode.requestFocus();
  }

  void _exit() =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);

  // ---- UI -----------------------------------------------------------------

  Widget _numberCell(_BillRow row, int value, ValueChanged<int> onChanged) =>
      row.locked
      ? InvoiceCell('$value', right: true)
      : InvoiceNumberCell(
          value: value,
          onChanged: (v) => setState(() => onChanged(v)),
        );

  Widget _table() => InvoiceTable(
    columnWidths: _columns,
    header: const TableRow(
      children: [
        InvoiceCell('Ser. ID', header: true),
        InvoiceCell('Service Name', header: true),
        InvoiceCell('Charge', header: true, right: true),
        InvoiceCell('Qty', header: true, right: true),
        InvoiceCell('Discount', header: true, right: true),
        InvoiceCell('Price', header: true, right: true),
        InvoiceCell(''),
      ],
    ),
    rows: [
      for (final row in _rows)
        TableRow(
          key: ObjectKey(row),
          decoration: row.locked
              ? BoxDecoration(color: Colors.amber.shade50)
              : null,
          children: [
            InvoiceCell(row.id),
            InvoiceCell(row.name),
            _numberCell(row, row.charge.round(), (v) => row.charge = v + 0.0),
            _numberCell(row, row.qty, (v) => row.qty = v),
            _numberCell(
              row,
              row.discount.round(),
              (v) => row.discount = v + 0.0,
            ),
            InvoiceCell(
              _money(row.total - row.discount.clamp(0, row.total)),
              right: true,
            ),
            if (row.added)
              InkWell(
                onTap: () => setState(() => _rows.remove(row)),
                child: const Icon(Icons.close, size: 18, color: Colors.red),
              )
            else
              const InvoiceCell(''),
          ],
        ),
      for (var i = _rows.length; i < _minRows; i++)
        TableRow(children: [for (var c = 0; c < 7; c++) const InvoiceCell('')]),
    ],
  );

  Widget _summaryPanel() => InvoiceSummaryPanel(
    children: [
      InvoiceSummaryRow('Total', InvoiceValueBox(_money(_total))),
      InvoiceSummaryRow('Discount', InvoiceValueBox(_money(_discount))),
      InvoiceSummaryRow('Payable', InvoiceValueBox(_money(_payable))),
      InvoiceSummaryRow('Advance', InvoiceValueBox(_money(_advance))),
      InvoiceSummaryRow(
        'Paid',
        InvoiceAmountBox(
          controller: _paidCtrl,
          onChanged: () => setState(() {}),
        ),
      ),
      InvoiceSummaryRow(
        _balance < 0 ? 'Refund' : 'Due',
        InvoiceValueBox(
          _money(_balance.abs()),
          background: _balance > 0
              ? const Color(0xFFFFE3E3)
              : const Color(0xFFD7F5D7),
        ),
      ),
      const SizedBox(height: 8),
      InvoiceActions(
        onSaveAndPrint: _saveAndPrint,
        onSaveAndContinue: _saveAndContinue,
        onExit: _exit,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final admission = _admission;
    return Scaffold(
      backgroundColor: invoiceBackground,
      appBar: AppBar(
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: const HospitalTopNav(active: AppRoutes.hospitalReleases),
      ),
      body: InvoicePage(
        title: 'Patient Release',
        children: [
          InvoiceRow([
            Expanded(
              flex: 2,
              child: PatientSearchInputField(
                controller: _admissionCtrl,
                focusNode: _admissionNode,
                autofocus: true,
                decoration: invoiceDecoration(
                  'Admitted Patient Search',
                  suffix: const Icon(Icons.search, size: 20),
                ),
                patients: [
                  for (final a in sampleAdmissions)
                    (a.patient, a.phone, a.number, a.bed.number, a.date),
                ],
                onSelect: _selectAdmission,
              ),
            ),
            InvoiceInfo('Patient Name', admission?.patient, flex: 2),
            InvoiceInfo('Phone', admission?.phone),
          ]),
          const SizedBox(height: 6),
          InvoiceRow([
            InvoiceInfo('Admission No', admission?.number),
            InvoiceInfo('Admission Date', admission?.date),
            InvoiceInfo('Bed No', admission?.bed.number),
            InvoiceInfo('Bed Type', admission?.bed.type),
          ]),
          const SizedBox(height: 6),
          InvoiceRow([
            Expanded(
              child: TextField(
                controller: _guardianCtrl,
                decoration: invoiceDecoration('C / O'),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _relationCtrl,
                decoration: invoiceDecoration('C / O Relation'),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    InvoiceRow([
                      Expanded(
                        child: SearchInputField(
                          controller: _searchCtrl,
                          focusNode: _searchNode,
                          nextFocusOnEmpty: _nameNode,
                          decoration: invoiceDecoration(
                            'Service Search',
                            suffix: const Icon(Icons.search, size: 20),
                          ),
                          items: sampleServices,
                          onSelect: _addService,
                          dialogBuilder: showHospitalServiceDialog,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _nameCtrl,
                          focusNode: _nameNode,
                          decoration: invoiceDecoration('Service Name'),
                          onSubmitted: _addManualService,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 5),
                    _table(),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _summaryPanel(),
            ],
          ),
        ],
      ),
    );
  }
}
