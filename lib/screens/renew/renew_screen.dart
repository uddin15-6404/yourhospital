import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/payment_history_item.dart' as history_models;
import '../../models/payment_method.dart' as payment_models;
import '../../models/renew_charge_package.dart';
import '../../services/renew_api.dart';

class RenewScreen extends StatefulWidget {
  const RenewScreen({super.key});

  @override
  State<RenewScreen> createState() => _RenewScreenState();
}

class _RenewScreenState extends State<RenewScreen> {
  final RenewApi _renewApi = RenewApi();
  int _selectedRenewalMonths = 1;
  int _historyPage = 1;
  static const int _historyPageSize = 5;
  final DateTime _currentExpiryDate = DateTime(2026, 6, 30);

  bool _loadingMethods = true;
  bool _loadingHistory = true;
  RenewChargePackage? _renewChargePackage;

  List<payment_models.PaymentMethod> _paymentMethods = [];
  final List<DurationOption> _fallbackDurationOptions = const [
    DurationOption(code: '1m', label: '1 month', months: 1),
    DurationOption(code: '2m', label: '2 months', months: 2),
    DurationOption(code: '3m', label: '3 months', months: 3),
    DurationOption(code: '6m', label: '6 months', months: 6),
    DurationOption(code: '12m', label: '1 year', months: 12),
  ];

  List<history_models.PaymentHistoryItem> _paymentHistory = [];

  @override
  void initState() {
    super.initState();
    _loadPaymentData();
  }

  Future<void> _loadPaymentData() async {
    await Future.wait([
      _loadPaymentMethods(),
      _loadPaymentHistory(),
      _loadRenewChargePackage(),
    ]);
  }

  Future<void> _loadPaymentMethods() async {
    setState(() => _loadingMethods = true);
    try {
      final methods = await _renewApi.getPaymentMethods();
      setState(() => _paymentMethods = methods);
    } catch (_) {
      setState(() => _paymentMethods = []);
    } finally {
      setState(() => _loadingMethods = false);
    }
  }

  Future<void> _loadPaymentHistory() async {
    setState(() => _loadingHistory = true);
    try {
      final history = await _renewApi.getPaymentHistory();
      setState(() {
        _paymentHistory = history;
        _historyPage = 1;
      });
    } catch (_) {
      setState(() => _paymentHistory = []);
    } finally {
      setState(() => _loadingHistory = false);
    }
  }

  Future<void> _loadRenewChargePackage() async {
    try {
      final package = await _renewApi.getRenewChargePackage();
      setState(() {
        _renewChargePackage = package;
        if (!package.items.any((item) => item.durationMonths == _selectedRenewalMonths) && package.items.isNotEmpty) {
          _selectedRenewalMonths = package.items.first.durationMonths;
        }
      });
    } catch (_) {
      setState(() => _renewChargePackage = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        leadingWidth: 120,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _buildBackButton(context),
          ),
        ),
        centerTitle: false,
        titleSpacing: 0,
        title: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1024),
          child: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
              Text(
                'Renew License',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Renew and review recent payment activity',
                style: GoogleFonts.manrope(
                  color: const Color(0xFF64748B),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromRGBO(0, 0, 0, 0.05),
                    blurRadius: 24,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 900;
                  return isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildRenewPanel()),
                            const SizedBox(width: 24),
                            Expanded(child: _buildHistoryPanel()),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildRenewPanel(),
                            const SizedBox(height: 24),
                            _buildHistoryPanel(),
                          ],
                        );
                },
              ),
            ),
          ),
        ),
      ),
    );
  } 

  Widget _buildRenewPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Renew Now',
          style: GoogleFonts.montserrat(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 24),
        _buildDurationSelector(),
        const SizedBox(height: 24),
        _buildRenewSummary(),
      ],
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.of(context).maybePop(),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2563EB),
        side: const BorderSide(color: Color(0xFF2563EB), width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: const Icon(Icons.arrow_back_ios_new, size: 16),
      label: Text(
        'Back',
        style: GoogleFonts.montserrat(
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildDurationSelector() {
    final durationItems = (_renewChargePackage?.items ?? []).map((item) {
      return DropdownMenuItem<int>(
        value: item.durationMonths,
        child: Text(
          item.displayLabelWithDuration,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0F172A),
          ),
        ),
      );
    }).toList();

    final items = durationItems.isNotEmpty
        ? durationItems
        : _fallbackDurationOptions.map((option) {
            return DropdownMenuItem<int>(
              value: option.months,
              child: Text(
                option.label,
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
            );
          }).toList();

    return DropdownButtonFormField<int>(
      initialValue: _selectedRenewalMonths,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Renewal duration',
        labelStyle: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF475569),
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFBFDBFE)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFBFDBFE)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
        ),
      ),
      icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF3B82F6)),
      items: items,
      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedRenewalMonths = value);
        }
      },
    );
  }

  int get _historyPageCount {
    return (_paymentHistory.length + _historyPageSize - 1) ~/ _historyPageSize;
  }

  List<history_models.PaymentHistoryItem> get _pagedPaymentHistory {
    final start = (_historyPage - 1) * _historyPageSize;
    return _paymentHistory.skip(start).take(_historyPageSize).toList();
  }

  Widget _buildRenewSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Total amount',
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_selectedRenewalAmount',
            style: GoogleFonts.montserrat(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Current expiry: ${_formatExpiry(_currentExpiryDate)}',
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '+ $_selectedRenewalDurationLabel → ${_formatExpiry(_selectedRenewalExpiryDate)}',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2563EB),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Renewal for $_selectedRenewalDurationLabel',
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _showPaymentMethodDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              'Pay Now',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _selectedRenewalDurationLabel {
    return _selectedRenewalMonths == 1 ? '1 month' : '$_selectedRenewalMonths months';
  }

  int? _renewChargePackageItemPrice(int months) {
    if (_renewChargePackage == null) {
      return null;
    }
    for (final item in _renewChargePackage!.items) {
      if (item.durationMonths == months) {
        return item.price;
      }
    }
    return null;
  }

  DateTime get _selectedRenewalExpiryDate {
    return _addMonths(_currentExpiryDate, _selectedRenewalMonths);
  }

  String _formatExpiry(DateTime date) {
    final months = [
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
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  DateTime _addMonths(DateTime date, int months) {
    final year = date.year + ((date.month - 1 + months) ~/ 12);
    final month = ((date.month - 1 + months) % 12) + 1;
    final day = date.day;
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day <= lastDayOfMonth ? day : lastDayOfMonth);
  }

  int get _selectedRenewalAmount {
    final itemAmount = _renewChargePackageItemPrice(_selectedRenewalMonths);
    if (itemAmount != null) {
      return itemAmount;
    }

    // Fallback pricing if items are not available.
    switch (_selectedRenewalMonths) {
      case 2:
        return 18000;
      case 3:
        return 26000;
      case 6:
        return 45000;
      case 12:
        return 88000;
      case 1:
      default:
        return 9800;
    }
  }

  void _showPaymentMethodDialog() {
    final rootContext = context;

    showDialog(
      context: rootContext,
      builder: (context) {
        final transactionController = TextEditingController();
        payment_models.PaymentMethod? selectedMethod;
        bool isSubmitting = false;
        String? dialogError;

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: StatefulBuilder(
            builder: (context, dialogSetState) {
                return ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 520,
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                ),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedMethod == null
                                    ? 'Select payment method'
                                    : 'Payment details',
                                style: GoogleFonts.montserrat(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (selectedMethod == null) ...[
                                Text(
                                  'Choose a payment method for the renewal.',
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close, color: Color(0xFF475569)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (selectedMethod == null) ...[
                        if (_loadingMethods) ...[
                          const Center(child: CircularProgressIndicator()),
                        ] else if (_paymentMethods.isEmpty) ...[
                          Center(
                            child: Text(
                              'No active payment methods found.',
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ] else ...[
                          ..._paymentMethods.map((method) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF8FAFC),
                                  foregroundColor: const Color(0xFF0F172A),
                                  padding: const EdgeInsets.all(18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  elevation: 0,
                                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                                ),
                                onPressed: () {
                                  dialogSetState(() {
                                    selectedMethod = method;
                                  });
                                },
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: 42,
                                      width: 42,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE2E8F0),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Center(
                                        child: Text(
                                          method.name.substring(0, 1),
                                          style: GoogleFonts.montserrat(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                            color: const Color(0xFF2563EB),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            method.name,
                                            style: GoogleFonts.montserrat(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            method.details ?? method.shortDetails ?? '',
                                            style: GoogleFonts.manrope(
                                              fontSize: 13,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF94A3B8)),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ] else ...[
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      selectedMethod!.name,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return Dialog(
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                            child: Padding(
                                              padding: const EdgeInsets.all(24),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    selectedMethod!.name,
                                                    style: GoogleFonts.montserrat(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w800,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),
                                                  Container(
                                                    width: 220,
                                                    height: 220,
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFFEDF2FF),
                                                      borderRadius: BorderRadius.circular(24),
                                                    ),
                                                    child: const Center(
                                                      child: Icon(
                                                        Icons.qr_code,
                                                        size: 120,
                                                        color: Color(0xFF2563EB),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 16),
                                                  Text(
                                                    'Scan this QR code with your payment app to pay.',
                                                    textAlign: TextAlign.center,
                                                    style: GoogleFonts.manrope(
                                                      fontSize: 14,
                                                      color: const Color(0xFF64748B),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 20),
                                                  ElevatedButton(
                                                    onPressed: () => Navigator.of(context).pop(),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: const Color(0xFF2563EB),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                      ),
                                                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
                                                    ),
                                                    child: Text(
                                                      'Close',
                                                      style: GoogleFonts.montserrat(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w700,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.qr_code, color: Color(0xFF2563EB)),
                                    label: Text(
                                      'Open QR code',
                                      style: GoogleFonts.manrope(
                                        fontSize: 14,
                                        color: const Color(0xFF2563EB),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(color: Color(0xFF2563EB)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'How to pay',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '1. Send the payment to ${_paymentDestinationLabel(selectedMethod!).toLowerCase()} ${_paymentDestinationValue(selectedMethod!)}.',
                                      style: GoogleFonts.manrope(
                                        fontSize: 13,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '2. Open the QR code if needed and complete the payment.',
                                      style: GoogleFonts.manrope(
                                        fontSize: 13,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '3. Copy the transaction ID and enter it below.',
                                      style: GoogleFonts.manrope(
                                        fontSize: 13,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _paymentDestinationLabel(selectedMethod!),
                                          style: GoogleFonts.manrope(
                                            fontSize: 12,
                                            color: const Color(0xFF94A3B8),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _paymentDestinationValue(selectedMethod!),
                                          style: GoogleFonts.montserrat(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Amount to pay',
                                          style: GoogleFonts.manrope(
                                            fontSize: 12,
                                            color: const Color(0xFF94A3B8),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '$_selectedRenewalAmount',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Transaction ID',
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF475569),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (dialogError != null) ...[
                          Text(
                            dialogError!,
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              color: const Color(0xFFEF4444),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        TextField(
                          controller: transactionController,
                          decoration: InputDecoration(
                            hintText: 'Enter transaction ID',
                            hintStyle: GoogleFonts.manrope(color: const Color(0xFF94A3B8)),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  final transactionId = transactionController.text.trim();
                                  if (selectedMethod == null) {
                                    dialogSetState(() {
                                      dialogError = 'Please choose a payment method.';
                                    });
                                    return;
                                  }
                                  if (transactionId.isEmpty) {
                                    dialogSetState(() {
                                      dialogError = 'Please enter the transaction ID.';
                                    });
                                    return;
                                  }

                                  final navigator = Navigator.of(rootContext);
                                  final messenger = ScaffoldMessenger.of(rootContext);

                                  dialogSetState(() {
                                    isSubmitting = true;
                                    dialogError = null;
                                  });

                                  try {
                                    await _renewApi.submitPayment(
                                      paymentMethodId: selectedMethod!.id,
                                      amount: _selectedRenewalAmount,
                                      renewalDurationMonths: _selectedRenewalMonths,
                                      transactionId: transactionId,
                                    );

                                    if (!mounted) return;
                                    navigator.pop();
                                    _loadPaymentHistory();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text('Payment submitted successfully.'),
                                        backgroundColor: const Color(0xFF16A34A),
                                      ),
                                    );
                                  } catch (error) {
                                    String message = 'Payment failed. Please try again.';
                                    if (error is DioException) {
                                      final responseData = error.response?.data;
                                      if (responseData is Map<String, dynamic>) {
                                        final errorText = responseData['error'] as String?;
                                        if (errorText != null && errorText.contains('duplicate transaction_id')) {
                                          message = 'This transaction ID has already been used.';
                                        }
                                      }
                                    }
                                    dialogSetState(() {
                                      dialogError = message;
                                    });
                                  } finally {
                                    dialogSetState(() {
                                      isSubmitting = false;
                                    });
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            isSubmitting ? 'Submitting...' : 'Submit',
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            dialogSetState(() {
                              selectedMethod = null;
                              transactionController.clear();
                            });
                          },
                          child: Text(
                            'Choose another method',
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

  Widget _buildHistoryPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment History',
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (_loadingHistory) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ] else if (_paymentHistory.isEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No payment history available.',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                ..._pagedPaymentHistory.map(_buildHistoryRow),
                if (_historyPageCount > 1) ...[
                  const Divider(height: 32, thickness: 1, color: Color(0xFFE2E8F0)),
                  _buildHistoryPagination(),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryPagination() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Page $_historyPage of $_historyPageCount',
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF475569),
          ),
        ),
        Row(
          children: [
            OutlinedButton(
              onPressed: _historyPage > 1
                  ? () => setState(() => _historyPage--) : null,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(44, 44),
              ),
              child: const Icon(Icons.chevron_left, size: 20),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: _historyPage < _historyPageCount
                  ? () => setState(() => _historyPage++) : null,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(44, 44),
              ),
              child: const Icon(Icons.chevron_right, size: 20),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHistoryRow(history_models.PaymentHistoryItem record) {
    final statusLabel = _buildStatusLabel(record.status);
    final statusColor = _buildStatusColor(record.status);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _paymentIcon(record.paymentMethod),
              color: const Color(0xFF334155),
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.paymentMethod,
                  style: GoogleFonts.montserrat(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  record.transactionId.isNotEmpty ? record.transactionId : 'No transaction id',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_buildDurationLabel(record.renewalDurationMonths)} • ${record.createdAt}',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${record.amount}',
                style: GoogleFonts.montserrat(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(
                  statusLabel,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _paymentIcon(String methodName) {
    switch (methodName.toLowerCase()) {
      case 'bkash':
        return Icons.mobile_friendly;
      case 'nagad':
        return Icons.qr_code_scanner;
      case 'rocket':
        return Icons.rocket_launch;
      case 'dbbl bank transfer':
      case 'dbbl':
        return Icons.account_balance;
      case 'visa card':
      case 'visa':
        return Icons.credit_card;
      default:
        return Icons.account_balance_wallet;
    }
  }

  String _paymentDestinationLabel(payment_models.PaymentMethod method) {
    switch (method.code.toLowerCase()) {
      case 'bkash':
        return 'Wallet number';
      case 'nagad':
        return 'Nagad number';
      case 'rocket':
        return 'Rocket number';
      case 'dbbl':
      case 'dbbl_bank':
      case 'dbbl bank transfer':
        return 'Account number';
      case 'visa_card':
      case 'visa':
        return 'Card number';
      default:
        return 'Payment details';
    }
  }

  String _paymentDestinationValue(payment_models.PaymentMethod method) {
    return method.walletNumber?.isNotEmpty == true
        ? method.walletNumber!
        : method.shortDetails ?? 'Not available';
  }

  String _buildStatusLabel(int status) {
    switch (status) {
      case 1:
        return 'Verified';
      case 2:
        return 'Failed';
      case 0:
      default:
        return 'Pending';
    }
  }

  Color _buildStatusColor(int status) {
    switch (status) {
      case 1:
        return const Color(0xFF16A34A);
      case 2:
        return const Color(0xFFEF4444);
      case 0:
      default:
        return const Color(0xFFF59E0B);
    }
  }

  String _buildDurationLabel(int? months) {
    if (months == null) {
      return 'One-time';
    }

    if (_renewChargePackage != null) {
      for (final item in _renewChargePackage!.items) {
        if (item.durationMonths == months && item.levelLabel?.isNotEmpty == true) {
          return item.levelLabel!;
        }
      }
    }

    if (months == 1) {
      return '1 month';
    }
    return '$months months';
  }
}

class DurationOption {
  final String code;
  final String label;
  final int months;

  const DurationOption({
    required this.code,
    required this.label,
    required this.months,
  });
}

