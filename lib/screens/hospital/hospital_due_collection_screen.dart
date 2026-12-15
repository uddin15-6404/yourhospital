import 'package:flutter/material.dart';

import '../../routes/routes.dart';
import '../../widgets/patient_search_input_field.dart';
import 'hospital_invoice_style.dart';
import 'hospital_sample_beds.dart';
import 'hospital_top_nav.dart';

class HospitalDueCollectionScreen extends StatefulWidget {
  const HospitalDueCollectionScreen({super.key});

  @override
  State<HospitalDueCollectionScreen> createState() =>
      _HospitalDueCollectionScreenState();
}

class _HospitalDueCollectionScreenState
    extends State<HospitalDueCollectionScreen> {
  static const double _admissionFee = 300;
  static const _minRows = 11;
  static const _columns = {
    0: FlexColumnWidth(1.6),
    1: FlexColumnWidth(1.6),
    2: FlexColumnWidth(4),
    3: FlexColumnWidth(1.4),
  };

  final _searchCtrl = TextEditingController();
  final _lessCtrl = TextEditingController();
  final _collectCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _searchNode = FocusNode();
  final _lessNode = FocusNode();
  final _collectNode = FocusNode();
  final _remarksNode = FocusNode();

  SampleAdmission? _admission;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _lessCtrl.dispose();
    _collectCtrl.dispose();
    _remarksCtrl.dispose();
    _searchNode.dispose();
    _lessNode.dispose();
    _collectNode.dispose();
    _remarksNode.dispose();
    super.dispose();
  }

  // ---- Calculations -------------------------------------------------------

  /// Payments received so far. Sample data.
  List<(String, String, String, double)> get _history =>
      _admission?.advances ?? const [];

  double get _total => _admission == null
      ? 0
      : _admissionFee + _admission!.bed.charge * _admission!.daysStayed;
  double get _paid => _history.fold(0, (sum, row) => sum + row.$4);

  /// Discount given now, at most what is still unpaid.
  double get _less => (double.tryParse(_lessCtrl.text) ?? 0).clamp(0, _unpaid);
  double get _unpaid => (_total - _paid).clamp(0, double.infinity);
  double get _due => _unpaid - _less;
  double get _collect => double.tryParse(_collectCtrl.text) ?? 0;
  double get _remaining => (_due - _collect).clamp(0, double.infinity);

  String _money(double value) => value.toStringAsFixed(0);

  // ---- Actions ------------------------------------------------------------

  void _selectAdmission(int index) {
    final admission = sampleAdmissions[index];
    setState(() {
      _admission = admission;
      _searchCtrl.text = admission.number;
      _lessCtrl.clear();
      _collectCtrl.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _collectNode.requestFocus();
    });
  }

  void _showMessage(String text, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  bool _validate() {
    final String? problem;
    if (_admission == null) {
      problem = 'Please select a patient';
    } else if (_collect <= 0 && _less <= 0) {
      problem = 'Please enter the amount to collect';
    } else if (_collect > _due) {
      problem = 'Collect amount is more than the due (${_money(_due)})';
    } else {
      problem = null;
    }
    if (problem == null) return true;
    _showMessage(problem, Colors.red.shade700);
    return false;
  }

  // TODO: save and print through the backend once the due API exists.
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
      _searchCtrl.clear();
      _lessCtrl.clear();
      _collectCtrl.clear();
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
      InvoiceSummaryRow('Total', InvoiceValueBox(_money(_total))),
      InvoiceSummaryRow('Paid', InvoiceValueBox(_money(_paid))),
      InvoiceSummaryRow(
        'Less',
        InvoiceAmountBox(
          controller: _lessCtrl,
          focusNode: _lessNode,
          onChanged: () => setState(() {}),
          onSubmitted: _collectNode.requestFocus,
        ),
      ),
      InvoiceSummaryRow(
        'Due',
        InvoiceValueBox(_money(_due), background: const Color(0xFFFFE3E3)),
      ),
      InvoiceSummaryRow(
        'Collect',
        InvoiceAmountBox(
          controller: _collectCtrl,
          focusNode: _collectNode,
          onChanged: () => setState(() {}),
          onSubmitted: _remarksNode.requestFocus,
        ),
      ),
      InvoiceSummaryRow('Balance', InvoiceValueBox(_money(_remaining))),
      const SizedBox(height: 8),
      TextField(
        controller: _remarksCtrl,
        focusNode: _remarksNode,
        maxLines: 2,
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
        bottom: const HospitalTopNav(active: AppRoutes.hospitalDueCollection),
      ),
      body: InvoicePage(
        title: 'Due Collection',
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
