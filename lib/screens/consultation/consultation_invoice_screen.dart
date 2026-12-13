import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../db/database.dart';
import '../../services/invoice_template_sync_service.dart';
import '../../routes/routes.dart';
import './consultation_top_nav.dart';
import '../../widgets/patient_search_input_field.dart';
import '../../widgets/doctor_search_input_field.dart';
import '../../widgets/pc_search_input_field.dart';
import '../../widgets/date_input_field.dart';
import '../../widgets/age_input_row.dart';
import '../../widgets/remark_input_field.dart';

class ConsultationInvoiceScreen extends StatefulWidget {
  const ConsultationInvoiceScreen({super.key});

  @override
  State<ConsultationInvoiceScreen> createState() =>
      _ConsultationInvoiceScreenState();
}

class _ConsultationInvoiceScreenState extends State<ConsultationInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pidCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  final _pcpCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  DateTime _dobDate = DateTime.now();
  final _ageYearCtrl = TextEditingController();
  final _ageMonthCtrl = TextEditingController();
  final _ageDayCtrl = TextEditingController();
  final _feeCtrl = TextEditingController(text: '500');
  final _paidCtrl = TextEditingController(text: '0');
  final _remarksCtrl = TextEditingController();
  String? _patientType = 'New';
  String? _sex;
  String? _blood = 'None / Not Available';
  bool _updatingFromDob = false;
  bool _updatingFromAge = false;
  bool _loadingPatients = true;

  final _pidNode = FocusNode();
  final _patientTypeNode = FocusNode();
  final _nameNode = FocusNode();
  final _addressNode = FocusNode();
  final _contactNode = FocusNode();
  final _dobNode = FocusNode();
  final _doctorNode = FocusNode();
  final _pcpNode = FocusNode();
  final _bloodNode = FocusNode();
  final _feeNode = FocusNode();
  final _paidNode = FocusNode();
  final _remarksNode = FocusNode();
  final _ageYearNode = FocusNode();
  final _ageMonthNode = FocusNode();
  final _ageDayNode = FocusNode();
  final _sexNode = FocusNode();

  List<(String, String, String, String, String)> _patients = [];

  final _doctors = const [
    ('Dr. Karim', '01711-111111', 'DR-001', 'Cardiology', 'Consultant'),
    ('Dr. Arif', '01722-222222', 'DR-002', 'Medicine', 'Assistant Professor'),
    ('Dr. Luna', '01733-333333', 'DR-003', 'Gynecology', 'Consultant'),
  ];

  final _pcs = const [
    ('PC One', '01755-100100', 'PC-001', 'Referral', 'Coordinator'),
    ('PC Two', '01755-200200', 'PC-002', 'Referral', 'Coordinator'),
    ('PC Three', '01755-300300', 'PC-003', 'Referral', 'Coordinator'),
  ];

  @override
  void dispose() {
    _pidCtrl.dispose();
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _doctorCtrl.dispose();
    _pcpCtrl.dispose();
    _dobCtrl.dispose();
    _feeNode.dispose();
    _paidNode.dispose();
    _remarksNode.dispose();
    _ageYearCtrl.removeListener(_onAgeChanged);
    _ageMonthCtrl.removeListener(_onAgeChanged);
    _ageDayCtrl.removeListener(_onAgeChanged);
    _pidNode.dispose();
    _patientTypeNode.dispose();
    _nameNode.dispose();
    _addressNode.dispose();
    _contactNode.dispose();
    _dobNode.dispose();
    _doctorNode.dispose();
    _pcpNode.dispose();
    _bloodNode.dispose();
    _ageYearCtrl.dispose();
    _ageMonthCtrl.dispose();
    _ageDayCtrl.dispose();
    _feeCtrl.dispose();
    _paidCtrl.dispose();
    _remarksCtrl.dispose();
    _ageYearNode.dispose();
    _ageMonthNode.dispose();
    _ageDayNode.dispose();
    _sexNode.dispose();
    super.dispose();
  }

  double get _fee => double.tryParse(_feeCtrl.text) ?? 0;
  double get _paid => double.tryParse(_paidCtrl.text) ?? 0;
  double get _due => (_fee - _paid).clamp(0, double.infinity);

  @override
  void initState() {
    super.initState();
    _dobCtrl.text = _formatDate(_dobDate);
    _ageYearCtrl.addListener(_onAgeChanged);
    _ageMonthCtrl.addListener(_onAgeChanged);
    _ageDayCtrl.addListener(_onAgeChanged);
    _updateAgeFromDob();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    final tuples = await DatabaseHelper.instance.getPatientTuples();
    if (!mounted) return;
    setState(() {
      _patients = tuples
          .map((p) => (p.$1, p.$2, p.$3, p.$4, _formatDateForSearch(p.$5)))
          .toList();
      _loadingPatients = false;
    });
  }

  String _formatDateForSearch(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return '${_monthNames[parsed.month - 1]} ${parsed.day.toString().padLeft(2, '0')}, ${parsed.year}';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _saveConsultation();
  }

  Future<void> _saveConsultation() async {
    final patientCode = _pidCtrl.text.trim();
    final doctorCode = _extractCode(_doctorCtrl.text.trim());
    final pcCode = _extractCode(_pcpCtrl.text.trim());
    final patient = await DatabaseHelper.instance.getPatientByPatientId(patientCode);
    if (patientCode.isEmpty || patient == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a valid patient from search')),
      );
      return;
    }
    if (doctorCode.isEmpty || doctorCode == _doctorCtrl.text.trim()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a valid doctor from search')),
      );
      return;
    }
    final invoiceNo = _generateInvoiceNo();

    await DatabaseHelper.instance.upsertConsultantInvoiceLocal(
      invoiceNo: invoiceNo,
      patientCode: patientCode,
      doctorCode: doctorCode,
      pcCode: pcCode.isEmpty ? null : pcCode,
      ticketNo: null,
      ticketStatus: null,
      patientType: _patientType,
      totalAmount: _fee.toInt(),
      payableAmount: _fee.toInt(),
      initialPaidAmount: _paid.toInt(),
      paidAmount: _paid.toInt(),
      dueAmount: _due.toInt(),
      dueCollection: 0,
      comment: _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Consultation saved locally ($invoiceNo)')),
    );

    // Generate and print the invoice
    await _printInvoice(invoiceNo, patient, doctorCode);
  }

  Future<void> _printInvoice(String invoiceNo, dynamic patient, String doctorCode) async {
    final pdf = pw.Document();
    
    // Try to get background from synced templates
    pw.ImageProvider? bgImage;
    try {
      final templateData = await DatabaseHelper.instance.getInvoiceTemplateByType('consultation');
      if (templateData != null && templateData['background_path'] != null) {
        final localPath = await InvoiceTemplateSyncService.instance.getLocalPath(templateData['background_path']);
        if (localPath != null) {
          bgImage = pw.MemoryImage(await File(localPath).readAsBytes());
        }
      }
    } catch (e) {
      // ignore template load error
    }

    // Fallback to asset if local sync not available
    bgImage ??= await imageFromAssetBundle('assets/invoice/bg.jpg');
    
    // Find doctor info
    final doctor = _doctors.firstWhere((d) => d.$3 == doctorCode, orElse: () => ('', '', '', '', ''));

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              // Background Image - Scale to fit A5 exactly
              pw.Positioned.fill(
                child: pw.Image(bgImage!, fit: pw.BoxFit.fill),
              ),
              
              // Invoice Content
              pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(30, 95, 30, 20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Header Info: Patient & Invoice Details
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          flex: 12,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _pdfInfoRow('Patient ID:', patient['patient_id'] ?? ''),
                              _pdfInfoRow('Name:', patient['name'] ?? ''),
                              _pdfInfoRow('Phone:', patient['phone'] ?? ''),
                              _pdfInfoRow('Age:', _calculateAgeDisplay(patient['dob'])),
                              _pdfInfoRow('Sex:', patient['gender'] ?? ''),
                              _pdfInfoRow('Address:', patient['address'] ?? ''),
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 10),
                        pw.Container(width: 1, height: 85, color: PdfColors.black),
                        pw.SizedBox(width: 15),
                        pw.Expanded(
                          flex: 10,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _pdfInfoRow('Invoice No:', invoiceNo),
                              _pdfInfoRow('Invoice Date:', _formatDate(DateTime.now())),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    pw.SizedBox(height: 15),
                    
                    // Consultation Details Section
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                      child: pw.Text(
                        'CONSULTATION DETAILS',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
                      ),
                    ),
                    pw.Divider(thickness: 0.5, height: 1),
                    pw.SizedBox(height: 5),
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          flex: 2,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('Doctor: ${doctor.$1}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
                              pw.Text('${doctor.$4}, ${doctor.$5}', style: const pw.TextStyle(fontSize: 7.5)),
                            ],
                          ),
                        ),
                        pw.Expanded(
                          flex: 1,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _pdfInfoRow('Doctor Code:', doctor.$3),
                            ],
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 8),
                    pw.Row(
                      children: [
                        pw.Expanded(child: _pdfInfoRow('Room:', 'N/A')),
                        pw.Expanded(child: _pdfInfoRow('Consultation Time:', 'N/A')),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      children: [
                        pw.Expanded(child: _pdfInfoRow('Ticket No:', 'DT-001')), 
                        pw.Expanded(child: _pdfInfoRow('Patient Type:', _patientType ?? 'New Patient')),
                      ],
                    ),
                    
                    pw.SizedBox(height: 15),
                    
                    // Payment Summary Section
                    pw.Container(
                      width: double.infinity,
                      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                      child: pw.Text(
                        'PAYMENT SUMMARY',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
                      ),
                    ),
                    pw.Container(
                      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 0.5)),
                      child: pw.Row(
                        children: [
                          pw.Expanded(
                            flex: 1,
                            child: pw.Center(
                              child: pw.Text(
                                _due <= 0 ? 'PAID' : 'DUE',
                                style: pw.TextStyle(
                                  fontSize: 24,
                                  fontWeight: pw.FontWeight.bold,
                                  color: _due <= 0 ? PdfColors.green : PdfColors.red,
                                ),
                              ),
                            ),
                          ),
                          pw.Container(width: 0.5, height: 60, color: PdfColors.black),
                          pw.Expanded(
                            flex: 1,
                            child: pw.Padding(
                              padding: const pw.EdgeInsets.all(6),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text('Payment Details:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8.5)),
                                  pw.SizedBox(height: 2),
                                  _pdfPaymentRow('Total Amount:', _fee.toInt().toString()),
                                  _pdfPaymentRow('Payable Amount:', _fee.toInt().toString()),
                                  _pdfPaymentRow('Paid Amount:', _paid.toInt().toString()),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    pw.SizedBox(height: 10),
                    pw.Text('Remarks: ${_remarksCtrl.text}', style: const pw.TextStyle(fontSize: 7.5)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Consultation_Invoice_$invoiceNo',
      format: PdfPageFormat.a5,
    );
  }

  pw.Widget _pdfInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(width: 80, child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
          pw.Expanded(child: pw.Text(value, style: const pw.TextStyle(fontSize: 10))),
        ],
      ),
    );
  }

  pw.Widget _pdfPaymentRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(value, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
        ],
      ),
    );
  }

  String _calculateAgeDisplay(String? dob) {
    if (dob == null || dob.isEmpty) return 'N/A';
    try {
      final birthDate = DateTime.parse(dob);
      final now = DateTime.now();
      int years = now.year - birthDate.year;
      int months = now.month - birthDate.month;
      int days = now.day - birthDate.day;

      if (days < 0) {
        months--;
        days += DateTime(now.year, now.month, 0).day;
      }
      if (months < 0) {
        years--;
        months += 12;
      }
      return 'Y$years M$months D$days';
    } catch (e) {
      return dob;
    }
  }

  String _extractCode(String text) {
    // Expected format: "CODE (Name)"
    final idx = text.indexOf(' ');
    if (idx == -1) return text;
    return text.substring(0, idx).trim();
  }

  String _generateInvoiceNo() {
    final now = DateTime.now();
    final yy = (now.year % 100).toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    final hh = now.hour.toString().padLeft(2, '0');
    final mi = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    return 'CI-$yy$mm$dd-$hh$mi$ss';
  }

  void _reset() {
    _formKey.currentState?.reset();
    _pidCtrl.clear();
    _nameCtrl.clear();
    _contactCtrl.clear();
    _addressCtrl.clear();
    _doctorCtrl.clear();
    _pcpCtrl.clear();
    _dobDate = DateTime.now();
    _dobCtrl.text = _formatDate(_dobDate);
    _updateAgeFromDob();
    _remarksCtrl.clear();
    _feeCtrl.text = '500';
    _paidCtrl.text = '0';
    setState(() {
      _patientType = 'New';
      _sex = null;
      _blood = 'None / Not Available';
    });
  }

  Future<void> _selectPatient(int index) async {
    final p = _patients[index];
    final details = await DatabaseHelper.instance.getPatientByPatientId(p.$3);
    if (!mounted) return;
    DateTime? parsedDob;
    try {
      final parts = p.$5.replaceAll(',', '').split(' ');
      if (parts.length == 3) {
        final month = _monthNames.indexWhere((m) => m == parts[0]);
        final day = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);
        if (month != -1 && day != null && year != null) {
          parsedDob = DateTime(year, month + 1, day);
        }
      }
    } catch (_) {}

    setState(() {
      _pidCtrl.text = p.$3;
      _nameCtrl.text = p.$1;
      _contactCtrl.text = p.$2 == 'N/A' ? '' : p.$2;
      _addressCtrl.text = p.$4 == 'N/A' ? '' : p.$4;

      final gender = details?['gender'] as String?;
      _sex = (gender == null || gender.trim().isEmpty) ? null : gender;

      final blood = details?['blood_group'] as String?;
      _blood = (blood == null || blood.trim().isEmpty)
          ? 'None / Not Available'
          : blood;

      if (parsedDob != null) {
        _dobDate = parsedDob;
        _dobCtrl.text = _formatDate(_dobDate);
      }
      _updateAgeFromDob();
    });
  }

  void _selectDoctor(int index) {
    final d = _doctors[index];
    setState(() {
      _doctorCtrl.text = '${d.$3} (${d.$1})';
    });
    FocusScope.of(context).requestFocus(_pcpNode);
  }

  void _selectPc(int index) {
    final pc = _pcs[index];
    setState(() {
      _pcpCtrl.text = '${pc.$3} (${pc.$1})';
    });
    FocusScope.of(context).requestFocus(_feeNode);
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}-${_monthNames[date.month - 1]}-${date.year}';

  void _updateAgeFromDob() {
    if (_updatingFromAge) return;
    _updatingFromDob = true;
    final today = DateTime.now();
    int years = today.year - _dobDate.year;
    if (today.month < _dobDate.month ||
        (today.month == _dobDate.month && today.day < _dobDate.day)) {
      years--;
    }
    final afterYears = DateTime(
      _dobDate.year + years,
      _dobDate.month,
      _dobDate.day,
    );
    int months = today.month - afterYears.month;
    if (today.day < afterYears.day) {
      months--;
    }
    if (months < 0) months += 12;
    final afterMonths = DateTime(
      afterYears.year,
      afterYears.month + months,
      afterYears.day,
    );
    final days = today.difference(afterMonths).inDays;
    _ageYearCtrl.text = years.toString();
    _ageMonthCtrl.text = months.toString();
    _ageDayCtrl.text = days.toString();
    _updatingFromDob = false;
  }

  void _onAgeChanged() {
    if (_updatingFromDob) return;
    _updatingFromAge = true;
    final today = DateTime.now();
    final years = int.tryParse(_ageYearCtrl.text) ?? 0;
    final months = int.tryParse(_ageMonthCtrl.text) ?? 0;
    final days = int.tryParse(_ageDayCtrl.text) ?? 0;
    DateTime dob = DateTime(today.year - years, today.month, today.day);
    dob = DateTime(dob.year, dob.month - months, dob.day);
    dob = dob.subtract(Duration(days: days));
    _dobDate = dob;
    _dobCtrl.text = _formatDate(dob);
    _updatingFromAge = false;
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = GoogleFonts.manrope(
      fontWeight: FontWeight.w700,
      color: Colors.black87,
      fontSize: 15,
    );

    InputDecoration decoration(String label, {Widget? suffix}) =>
        InputDecoration(
          labelText: label,
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          labelStyle: TextStyle(
            color: Colors.blue.shade600,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          isDense: true,
          visualDensity: const VisualDensity(horizontal: -0.5, vertical: -0.5),
          filled: true,
          fillColor: const Color(0xFFF1F4F8),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: const Color(0xFF9BB9E4).withValues(alpha: 0.9),
              width: 1.1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: const Color(0xFF9BB9E4).withValues(alpha: 0.9),
              width: 1.1,
            ),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Color(0xFF2F6FED), width: 1.3),
          ),
          suffixIcon: suffix,
        );

    Widget field(String label, Widget child) => child;

    Widget formSection() => Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.lightBlue.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: Color(0xFF0F6DDC),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Consultant Ticket & Invoice',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F6DDC),
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_loadingPatients)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: field(
                          'Patient ID',
                          PatientSearchInputField(
                            controller: _pidCtrl,
                            decoration: decoration(
                              'Search by name, phone, or ID',
                              suffix: const Icon(Icons.search),
                            ),
                            patients: _patients,
                            onSelect: (index) => _selectPatient(index),
                            focusNode: _pidNode,
                            nextFocusOnEmpty: _patientTypeNode,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: field(
                          'Patient Type',
                          SizedBox(
                            height: 40,
                            child: DropdownButtonFormField<String>(
                              isDense: true,
                              isExpanded: true,
                              initialValue: _patientType,
                              decoration: decoration('Patient Type').copyWith(
                                isCollapsed: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                constraints: const BoxConstraints.tightFor(
                                  height: 40,
                                ),
                              ),
                              focusNode: _patientTypeNode,
                              items: const ['New', 'Returning']
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                setState(() => _patientType = v);
                                FocusScope.of(context).requestFocus(_nameNode);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameCtrl,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Name required' : null,
                    decoration: decoration('Full name'),
                    focusNode: _nameNode,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) =>
                        FocusScope.of(context).requestFocus(_addressNode),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressCtrl,
                    maxLines: 1,
                    decoration: decoration('Present Address'),
                    focusNode: _addressNode,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) =>
                        FocusScope.of(context).requestFocus(_contactNode),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _contactCtrl,
                          keyboardType: TextInputType.phone,
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Contact required'
                              : null,
                          decoration: decoration('Contact No'),
                          focusNode: _contactNode,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              FocusScope.of(context).requestFocus(_dobNode),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: DateInputField(
                          label: 'DOB',
                          controller: _dobCtrl,
                          initialDate: _dobDate,
                          firstDate: DateTime(1900),
                          lastDate: DateTime(DateTime.now().year + 2),
                          focusNode: _dobNode,
                          onChanged: (d) {
                            setState(() => _dobDate = d);
                            _updateAgeFromDob();
                          },
                          nextFocus: _ageYearNode,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: AgeInputRow(
                          yearCtrl: _ageYearCtrl,
                          monthCtrl: _ageMonthCtrl,
                          dayCtrl: _ageDayCtrl,
                          yearNode: _ageYearNode,
                          monthNode: _ageMonthNode,
                          dayNode: _ageDayNode,
                          nextFocus: _sexNode,
                          decoration: (label) => decoration(label),
                          labelStyle: labelStyle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          initialValue: _sex,
                          decoration: decoration('Sex'),
                          validator: (v) => v == null ? 'Select sex' : null,
                          items: const ['Male', 'Female', 'Other']
                              .map(
                                (s) =>
                                    DropdownMenuItem(value: s, child: Text(s)),
                              )
                              .toList(),
                          focusNode: _sexNode,
                          onChanged: (v) {
                            setState(() => _sex = v);
                            FocusScope.of(context).requestFocus(_bloodNode);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 760;
                      if (isWide) {
                        return Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 40,
                                child: DropdownButtonFormField<String>(
                                  isDense: true,
                                  isExpanded: true,
                                  initialValue: _blood,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                  decoration: decoration('Blood Group')
                                      .copyWith(
                                        isCollapsed: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 4,
                                            ),
                                        constraints:
                                            const BoxConstraints.tightFor(
                                              height: 40,
                                            ),
                                      ),
                                  items:
                                      const [
                                            'None / Not Available',
                                            'A+ (Positive)',
                                            'A- (Negative)',
                                            'B+ (Positive)',
                                            'B- (Negative)',
                                            'AB+ (Positive)',
                                            'AB- (Negative)',
                                            'O+ (Positive)',
                                            'O- (Negative)',
                                          ]
                                          .map(
                                            (b) => DropdownMenuItem(
                                              value: b,
                                              child: Text(b),
                                            ),
                                          )
                                          .toList(),
                                  focusNode: _bloodNode,
                                  onChanged: (v) {
                                    setState(() => _blood = v);
                                    FocusScope.of(
                                      context,
                                    ).requestFocus(_doctorNode);
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DoctorSearchInputField(
                                controller: _doctorCtrl,
                                decoration: decoration(
                                  'DR Code/Name',
                                  suffix: const Icon(Icons.search),
                                ),
                                doctors: _doctors,
                                onSelect: _selectDoctor,
                                focusNode: _doctorNode,
                                nextFocusOnEmpty: _pcpNode,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: PcSearchInputField(
                                controller: _pcpCtrl,
                                decoration: decoration('PC Code/Name'),
                                pcs: _pcs,
                                onSelect: _selectPc,
                                focusNode: _pcpNode,
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          SizedBox(
                            height: 40,
                            child: DropdownButtonFormField<String>(
                              isDense: true,
                              isExpanded: true,
                              initialValue: _blood,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              decoration: decoration('Blood Group').copyWith(
                                isCollapsed: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                constraints: const BoxConstraints.tightFor(
                                  height: 40,
                                ),
                              ),
                              items:
                                  const [
                                        'None / Not Available',
                                        'A+ (Positive)',
                                        'A- (Negative)',
                                        'B+ (Positive)',
                                        'B- (Negative)',
                                        'AB+ (Positive)',
                                        'AB- (Negative)',
                                        'O+ (Positive)',
                                        'O- (Negative)',
                                      ]
                                      .map(
                                        (b) => DropdownMenuItem(
                                          value: b,
                                          child: Text(b),
                                        ),
                                      )
                                      .toList(),
                              focusNode: _bloodNode,
                              onChanged: (v) {
                                setState(() => _blood = v);
                                FocusScope.of(
                                  context,
                                ).requestFocus(_doctorNode);
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: DoctorSearchInputField(
                                  controller: _doctorCtrl,
                                  decoration: decoration(
                                    'DR Code/Name',
                                    suffix: const Icon(Icons.search),
                                  ),
                                  doctors: _doctors,
                                  onSelect: _selectDoctor,
                                  focusNode: _doctorNode,
                                  nextFocusOnEmpty: _pcpNode,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: PcSearchInputField(
                                  controller: _pcpCtrl,
                                  decoration: decoration('PC Code/Name'),
                                  pcs: _pcs,
                                  onSelect: _selectPc,
                                  focusNode: _pcpNode,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    Widget sideColumn() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaymentSummary(
          feeCtrl: _feeCtrl,
          paidCtrl: _paidCtrl,
          remarksCtrl: _remarksCtrl,
          due: _due,
          onChanged: () => setState(() {}),
          feeNode: _feeNode,
          paidNode: _paidNode,
          remarksNode: _remarksNode,
          onSubmit: _submit,
        ),
        _actionButton(
          label: 'Save & Print',
          icon: Icons.print_outlined,
          color: const Color(0xFF3B82F6),
          onPressed: _submit,
        ),
        const SizedBox(height: 10),
        _actionButton(
          label: 'Save & Continue',
          icon: Icons.save_alt_outlined,
          color: const Color(0xFF59A174),
          onPressed: _submit,
        ),
        const SizedBox(height: 10),
        _actionButton(
          label: 'Reset Form',
          icon: Icons.refresh,
          color: const Color(0xFFE3A500),
          foreground: Colors.black87,
          onPressed: _reset,
        ),
        const SizedBox(height: 10),
        _actionButton(
          label: 'Exit',
          icon: Icons.close,
          color: const Color(0xFF5D6571),
          onPressed: () =>
              Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: const ConsultationTopNav(active: AppRoutes.consultation),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth.clamp(0.0, 980.0);
            final isWide = maxWidth >= 900;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: formSection()),
                            const SizedBox(width: 16),
                            SizedBox(width: 320, child: sideColumn()),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            formSection(),
                            const SizedBox(height: 16),
                            sideColumn(),
                            const SizedBox(height: 12),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    Color? foreground,
    bool dimmed = false,
    VoidCallback? onPressed,
  }) {
    final bg = dimmed || onPressed == null ? color.withValues(alpha: 0.35) : color;
    final fg = dimmed ? Colors.grey.shade700 : foreground ?? Colors.white;
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(
        label,
        style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
      ),
    );
  }

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
}

class _PaymentSummary extends StatelessWidget {
  const _PaymentSummary({
    required this.feeCtrl,
    required this.paidCtrl,
    required this.remarksCtrl,
    required this.due,
    required this.onChanged,
    required this.feeNode,
    required this.paidNode,
    required this.remarksNode,
    required this.onSubmit,
  });

  final TextEditingController feeCtrl;
  final TextEditingController paidCtrl;
  final TextEditingController remarksCtrl;
  final double due;
  final VoidCallback onChanged;
  final FocusNode feeNode;
  final FocusNode paidNode;
  final FocusNode remarksNode;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    InputDecoration decoration(String hint) => InputDecoration(
      labelText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      labelStyle: TextStyle(
        color: Colors.blue.shade600,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      isDense: true,
      visualDensity: const VisualDensity(horizontal: -0.5, vertical: -0.5),
      filled: true,
      fillColor: const Color(0xFFF1F4F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: const Color(0xFF9BB9E4).withValues(alpha: 0.9),
          width: 1.1,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: const Color(0xFF9BB9E4).withValues(alpha: 0.9),
          width: 1.1,
        ),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: Color(0xFF2F6FED), width: 1.3),
      ),
    );

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 8,
      shadowColor: Colors.black12,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F6DDC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Text(
                  'Payment Summary',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F6DDC),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _row(
              'Consultation Fee',
              feeCtrl,
              decoration,
              onChanged,
              focusNode: feeNode,
              nextFocus: paidNode,
              action: TextInputAction.next,
            ),
            const SizedBox(height: 10),
            _row(
              'Paid Amount',
              paidCtrl,
              decoration,
              onChanged,
              focusNode: paidNode,
              nextFocus: remarksNode,
              action: TextInputAction.next,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4F4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Text(
                    'Due Amount',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w800,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    due.toStringAsFixed(0),
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      color: Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Remarks:',
              style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            RemarkInputField(
              controller: remarksCtrl,
              focusNode: remarksNode,
              decoration: decoration('Any additional notes...'),
              onSubmit: onSubmit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    String label,
    TextEditingController ctrl,
    InputDecoration Function(String) deco,
    VoidCallback onChanged, {
    FocusNode? focusNode,
    FocusNode? nextFocus,
    TextInputAction action = TextInputAction.next,
    bool allowMultiline = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 140,
          child: TextFormField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            onChanged: (_) => onChanged(),
            decoration: deco('0'),
            textAlign: TextAlign.right,
            focusNode: focusNode,
            textInputAction: action,
            onFieldSubmitted: (_) {
              if (nextFocus != null) {
                FocusScope.of(nextFocus.context!).requestFocus(nextFocus);
              }
            },
            maxLines: allowMultiline ? null : 1,
          ),
        ),
      ],
    );
  }
}


