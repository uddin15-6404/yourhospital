import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';

class ConfigPrefixScreen extends StatefulWidget {
  const ConfigPrefixScreen({super.key});

  @override
  State<ConfigPrefixScreen> createState() => _ConfigPrefixScreenState();
}

class _ConfigPrefixScreenState extends State<ConfigPrefixScreen> {
  static const _moduleOrder = [
    'patient',
    'diagnostics',
    'opd',
    'consultation',
    'admission',
    'pcp',
    'pharmacy',
    'accounts',
  ];

  static const _moduleLabels = {
    'patient': 'Patient ID',
    'diagnostics': 'Diagnostics Invoice',
    'opd': 'OPD Invoice',
    'consultation': 'Consultation Invoice',
    'admission': 'Admission',
    'pcp': 'PCP Code',
    'pharmacy': 'Pharmacy Sale',
    'accounts': 'Accounts Voucher',
  };

  static const _defaultPrefixes = {
    'patient': 'P-',
    'diagnostics': 'D-',
    'opd': 'OPD-',
    'consultation': 'C-',
    'admission': 'ADM-',
    'pcp': 'PCP-',
    'pharmacy': 'PS-',
    'accounts': 'V-',
  };

  static const _formatItems = <({String value, String label})>[
    (value: 'prefix-yymmdd-number', label: 'Prefix + YYMMDD + Number'),
    (value: 'prefixyymmddnumber', label: 'PrefixYYMMDDNumber'),
    (value: 'prefix-yymm-number', label: 'Prefix + YYMM + Number'),
    (value: 'prefixyymmnumber', label: 'PrefixYYMMNumber'),
    (value: 'prefix-yy-number', label: 'Prefix + YY + Number'),
    (value: 'prefixyynumber', label: 'PrefixYYNumber'),
    (value: 'prefix-number', label: 'Prefix + Number'),
    (value: 'prefixnumber', label: 'PrefixNumber'),
  ];

  static const _resetOptions = ['Daily', 'Monthly', 'Yearly'];

  final Map<String, TextEditingController> _prefixCtrls = {};
  final Map<String, TextEditingController> _startCtrls = {};
  final Map<String, String> _selectedFormats = {};
  final Map<String, String> _selectedResets = {};

  @override
  void initState() {
    super.initState();
    _applyDefaults();
  }

  void _applyDefaults() {
    for (final key in _moduleOrder) {
      _prefixCtrls.putIfAbsent(
        key,
        () => TextEditingController(text: _defaultPrefixes[key] ?? ''),
      );
      _startCtrls.putIfAbsent(key, () => TextEditingController(text: '1'));
      _selectedFormats[key] = 'prefix-yymmdd-number';
      _selectedResets[key] = 'Monthly';
    }
  }

  @override
  void dispose() {
    for (final c in _prefixCtrls.values) {
      c.dispose();
    }
    for (final c in _startCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _resetDefaults() {
    setState(() {
      for (final key in _moduleOrder) {
        _prefixCtrls[key]?.text = _defaultPrefixes[key] ?? '';
        _startCtrls[key]?.text = '1';
        _selectedFormats[key] = 'prefix-yymmdd-number';
        _selectedResets[key] = 'Monthly';
      }
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Defaults restored')));
  }

  void _saveSettings() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Prefix settings saved')));
  }

  String _preview(String moduleKey) {
    final now = DateTime.now();
    final yy = (now.year % 100).toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    final prefix = _prefixCtrls[moduleKey]?.text.trim() ?? '';
    final start = (_startCtrls[moduleKey]?.text.trim().isEmpty ?? true)
        ? '1'
        : _startCtrls[moduleKey]!.text.trim();
    final format = _selectedFormats[moduleKey] ?? 'prefix-yymmdd-number';

    switch (format) {
      case 'prefix-yymmdd-number':
        return '$prefix$yy$mm$dd-$start';
      case 'prefixyymmddnumber':
        return '$prefix$yy$mm$dd$start';
      case 'prefix-yymm-number':
        return '$prefix$yy$mm-$start';
      case 'prefixyymmnumber':
        return '$prefix$yy$mm$start';
      case 'prefix-yy-number':
        return '$prefix$yy-$start';
      case 'prefixyynumber':
        return '$prefix$yy$start';
      case 'prefix-number':
        return '$prefix$start';
      case 'prefixnumber':
        return '$prefix$start';
      default:
        return '$prefix$start';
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
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(
                  context,
                ).pushReplacementNamed(AppRoutes.config),
                icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                label: Text(
                  'Back',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Prefix Settings',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Configure prefix format, start number, and reset cycle',
                    style: GoogleFonts.manrope(
                      color: const Color(0xFF64748B),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 2),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF64748B),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _resetDefaults,
                icon: const Icon(Icons.history, size: 20),
                label: Text(
                  'Reset Defaults',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F6FED),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _saveSettings,
                icon: const Icon(Icons.save_alt_outlined, size: 20),
                label: Text(
                  'Save Settings',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.settings_suggest_outlined,
                          color: Color(0xFF2F6FED),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Numbering Configuration',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: const Color(0xFF2F6FED),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildPrefixTable(),
                  _buildInfoFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrefixTable() {
    return Column(
      children: [
        // Table Header
        Container(
          color: const Color(0xFF87CEFF),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'MODULE',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'PREFIX',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Text(
                  'FORMAT',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'START NO',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'RESET',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'PREVIEW',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Table Body
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _moduleOrder.length,
          separatorBuilder: (context, index) =>
              const Divider(height: 1, color: Color(0xFFEDF2F7)),
          itemBuilder: (context, index) {
            final key = _moduleOrder[index];
            return _buildPrefixRow(key, index);
          },
        ),
      ],
    );
  }

  Widget _buildPrefixRow(String key, int index) {
    final label = _moduleLabels[key] ?? key;
    final prefixCtrl = _prefixCtrls[key]!;
    final startCtrl = _startCtrls[key]!;
    final format = _selectedFormats[key]!;
    final reset = _selectedResets[key]!;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
      decoration: BoxDecoration(
        color: index % 2 == 1 ? const Color(0xFFF7FAFC) : Colors.white,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: const Color(0xFF1E293B),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _buildInlineField(prefixCtrl),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _buildInlineDropdown(
                value: format,
                items: _formatItems
                    .map(
                      (f) => DropdownMenuItem(
                        value: f.value,
                        child: Text(
                          f.label,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedFormats[key] = v);
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _buildInlineField(startCtrl, isNumber: true),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _buildInlineDropdown(
                value: reset,
                items: _resetOptions
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(r, style: const TextStyle(fontSize: 13)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedResets[key] = v);
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _preview(key),
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: const Color(0xFF2F6FED),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineField(
    TextEditingController controller, {
    bool isNumber = false,
  }) {
    return SizedBox(
      height: 36,
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        inputFormatters: isNumber
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF2F6FED), width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildInlineDropdown({
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return SizedBox(
      height: 36,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        items: items,
        onChanged: onChanged,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down, size: 18),
        style: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1E293B),
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 0,
          ),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF2F6FED), width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 20, color: Color(0xFF64748B)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Format controls invoice/ID pattern. Start Number sets first serial. Reset controls when serial starts again.',
              style: GoogleFonts.manrope(
                fontSize: 13,
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
