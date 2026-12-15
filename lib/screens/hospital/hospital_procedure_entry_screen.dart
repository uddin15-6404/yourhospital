import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../routes/routes.dart';
import '../../widgets/patient_search_input_field.dart';
import 'hospital_invoice_style.dart';
import 'hospital_sample_beds.dart';
import 'hospital_services.dart';
import 'hospital_top_nav.dart';

class HospitalProcedureEntryScreen extends StatefulWidget {
  const HospitalProcedureEntryScreen({super.key});

  @override
  State<HospitalProcedureEntryScreen> createState() =>
      _HospitalProcedureEntryScreenState();
}

class _ProcedureRow {
  _ProcedureRow({required this.id, required this.name, this.charge = 0});

  final String id;
  final String name;
  double charge;
  int qty = 1;

  double get price => charge * qty;
}

class _HospitalProcedureEntryScreenState
    extends State<HospitalProcedureEntryScreen> {
  static const _minRows = 11;
  static const _columns = {
    0: FlexColumnWidth(1.3),
    1: FlexColumnWidth(4.4),
    2: FlexColumnWidth(1.4),
    3: FlexColumnWidth(0.9),
    4: FlexColumnWidth(1.4),
    5: FlexColumnWidth(0.6),
  };

  final _admissionCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _admissionNode = FocusNode();
  final _searchNode = FocusNode();
  final _nameNode = FocusNode();

  SampleAdmission? _admission;
  final List<_ProcedureRow> _rows = [];

  @override
  void dispose() {
    _admissionCtrl.dispose();
    _searchCtrl.dispose();
    _nameCtrl.dispose();
    _admissionNode.dispose();
    _searchNode.dispose();
    _nameNode.dispose();
    super.dispose();
  }

  double get _total => _rows.fold(0, (sum, row) => sum + row.price);

  String _money(double value) => value.toStringAsFixed(0);

  // ---- Actions ------------------------------------------------------------

  void _selectAdmission(int index) {
    final admission = sampleAdmissions[index];
    setState(() {
      _admission = admission;
      _admissionCtrl.text = admission.number;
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
      final existing = _rows.where((r) => r.id == id);
      if (existing.isEmpty) {
        _rows.add(
          _ProcedureRow(
            id: id,
            name: name,
            charge: sampleServiceCharges[id] ?? 0,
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
      _rows.add(_ProcedureRow(id: '', name: name));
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
    final missing = [
      if (_admission == null) 'Patient',
      if (_rows.isEmpty) 'Service',
    ];
    if (missing.isEmpty) return true;
    _showMessage('Please add: ${missing.join(', ')}', Colors.red.shade700);
    return false;
  }

  // TODO: save and print through the backend once the procedure API exists.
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
      _admissionCtrl.clear();
      _searchCtrl.clear();
      _nameCtrl.clear();
    });
    _admissionNode.requestFocus();
  }

  void _exit() =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);

  // ---- UI -----------------------------------------------------------------

  Widget _table() => InvoiceTable(
    columnWidths: _columns,
    header: const TableRow(
      children: [
        InvoiceCell('Ser. ID', header: true),
        InvoiceCell('Service Name', header: true),
        InvoiceCell('Charge', header: true, right: true),
        InvoiceCell('Qty', header: true, right: true),
        InvoiceCell('Price', header: true, right: true),
        InvoiceCell(''),
      ],
    ),
    rows: [
      for (final row in _rows)
        TableRow(
          key: ObjectKey(row),
          children: [
            InvoiceCell(row.id),
            InvoiceCell(row.name),
            InvoiceNumberCell(
              value: row.charge.round(),
              onChanged: (v) => setState(() => row.charge = v.toDouble()),
            ),
            InvoiceNumberCell(
              value: row.qty,
              onChanged: (v) => setState(() => row.qty = v),
            ),
            InvoiceCell(_money(row.price), right: true),
            InkWell(
              onTap: () => setState(() => _rows.remove(row)),
              child: const Icon(Icons.close, size: 18, color: Colors.red),
            ),
          ],
        ),
      for (var i = _rows.length; i < _minRows; i++)
        TableRow(children: [for (var c = 0; c < 6; c++) const InvoiceCell('')]),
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
        bottom: const HospitalTopNav(active: AppRoutes.hospitalProcedureEntry),
      ),
      body: InvoicePage(
        title: 'Procedure Entry',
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
              InvoiceSummaryPanel(
                children: [
                  InvoiceSummaryRow(
                    'Items',
                    InvoiceValueBox('${_rows.length}'),
                  ),
                  InvoiceSummaryRow(
                    'Total',
                    InvoiceValueBox(
                      _money(_total),
                      background: const Color(0xFFD7F5D7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  InvoiceActions(
                    onSaveAndPrint: _saveAndPrint,
                    onSaveAndContinue: _saveAndContinue,
                    onExit: _exit,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
