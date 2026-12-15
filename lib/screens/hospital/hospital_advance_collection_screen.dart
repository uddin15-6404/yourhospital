import 'package:flutter/material.dart';

import '../../routes/routes.dart';
import '../../widgets/patient_search_input_field.dart';
import 'hospital_invoice_style.dart';
import 'hospital_sample_beds.dart';
import 'hospital_top_nav.dart';

class HospitalAdvanceCollectionScreen extends StatefulWidget {
  const HospitalAdvanceCollectionScreen({super.key});

  @override
  State<HospitalAdvanceCollectionScreen> createState() =>
      _HospitalAdvanceCollectionScreenState();
}

class _HospitalAdvanceCollectionScreenState
    extends State<HospitalAdvanceCollectionScreen> {
  static const _minRows = 11;
  static const _columns = {
    0: FlexColumnWidth(1.6),
    1: FlexColumnWidth(1.6),
    2: FlexColumnWidth(4),
    3: FlexColumnWidth(1.4),
  };

  final _searchCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _searchNode = FocusNode();
  final _amountNode = FocusNode();
  final _remarksNode = FocusNode();

  SampleAdmission? _admission;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _amountCtrl.dispose();
    _remarksCtrl.dispose();
    _searchNode.dispose();
    _amountNode.dispose();
    _remarksNode.dispose();
    super.dispose();
  }

  // ---- Data ---------------------------------------------------------------

  /// Earlier advances of the selected patient. Sample data.
  List<(String, String, String, double)> get _history =>
      _admission?.advances ?? const [];

  double get _previous => _history.fold(0, (sum, row) => sum + row.$4);
  double get _amount => double.tryParse(_amountCtrl.text) ?? 0;

  String _money(double value) => value.toStringAsFixed(0);

  // ---- Actions ------------------------------------------------------------

  void _selectAdmission(int index) {
    final admission = sampleAdmissions[index];
    setState(() {
      _admission = admission;
      _searchCtrl.text = admission.number;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _amountNode.requestFocus();
    });
  }

  void _showMessage(String text, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  bool _validate() {
    final missing = [
      if (_admission == null) 'Patient',
      if (_amount <= 0) 'Advance Amount',
    ];
    if (missing.isEmpty) return true;
    _showMessage('Please fill: ${missing.join(', ')}', Colors.red.shade700);
    return false;
  }

  // TODO: save and print through the backend once the advance API exists.
  void _saveAndPrint() {
    if (!_validate()) return;
    _showMessage(
      'Design preview only, nothing was saved or printed.',
      const Color(0xFF0F6DDC),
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
      _searchCtrl.clear();
      _amountCtrl.clear();
      _remarksCtrl.clear();
    });
    _searchNode.requestFocus();
  }

  void _exit() =>
      Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);

  // ---- UI -----------------------------------------------------------------

  Widget _table() {
    final history = _history;
    return InvoiceTable(
      columnWidths: _columns,
      header: const TableRow(
        children: [
          InvoiceCell('Receipt No', header: true),
          InvoiceCell('Date', header: true),
          InvoiceCell('Remarks', header: true),
          InvoiceCell('Amount', header: true, right: true),
        ],
      ),
      rows: [
        for (final (receipt, date, remarks, amount) in history)
          TableRow(
            children: [
              InvoiceCell(receipt),
              InvoiceCell(date),
              InvoiceCell(remarks),
              InvoiceCell(_money(amount), right: true),
            ],
          ),
        for (var i = history.length; i < _minRows; i++)
          TableRow(
            children: [for (var c = 0; c < 4; c++) const InvoiceCell('')],
          ),
      ],
    );
  }

  Widget _summaryPanel() => InvoiceSummaryPanel(
    children: [
      InvoiceSummaryRow('Previous', InvoiceValueBox(_money(_previous))),
      InvoiceSummaryRow(
        'Advance',
        InvoiceAmountBox(
          controller: _amountCtrl,
          focusNode: _amountNode,
          onChanged: () => setState(() {}),
          onSubmitted: _remarksNode.requestFocus,
        ),
      ),
      InvoiceSummaryRow(
        'Total',
        InvoiceValueBox(
          _money(_previous + _amount),
          background: const Color(0xFFD7F5D7),
        ),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _remarksCtrl,
        focusNode: _remarksNode,
        maxLines: 3,
        decoration: invoiceDecoration('Remarks'),
      ),
      const SizedBox(height: 10),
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
        bottom: const HospitalTopNav(
          active: AppRoutes.hospitalAdvanceCollection,
        ),
      ),
      body: InvoicePage(
        title: 'Advance Collection',
        children: [
          InvoiceRow([
            Expanded(
              flex: 2,
              child: PatientSearchInputField(
                controller: _searchCtrl,
                focusNode: _searchNode,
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
              Expanded(child: _table()),
              const SizedBox(width: 8),
              _summaryPanel(),
            ],
          ),
        ],
      ),
    );
  }
}
