import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class ConfigReportTemplateScreen extends StatefulWidget {
  const ConfigReportTemplateScreen({super.key});

  @override
  State<ConfigReportTemplateScreen> createState() => _ConfigReportTemplateScreenState();
}

class _ConfigReportTemplateScreenState extends State<ConfigReportTemplateScreen> {
  final _headerCtrl = TextEditingController(text: 'Diagnostic Center\nAddress Line\nPhone');
  final _footerCtrl = TextEditingController(text: 'End of Report');
  bool _showSignature = true;
  bool _showLogo = true;
  String _layout = 'Classic';

  final _templates = ['Classic', 'Compact', 'Wide'];

  @override
  void dispose() {
    _headerCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 128,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.config),
            icon: const Icon(Icons.arrow_back_ios_new, size: 16),
            label: Text(
              'Back',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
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
                    _formCard(),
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
        Text('Config · Report Template Settings',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next Field, Tab = Next, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.save_alt_outlined, size: 18),
          label: const Text('Save Template'),
        ),
      ],
    );
  }

  Widget _formCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Template Options', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _dropdown(
                  label: 'Layout Style',
                  value: _layout,
                  items: _templates,
                  onChanged: (v) => setState(() => _layout = v ?? 'Classic'),
                  width: 200,
                ),
                _toggle('Show Logo', _showLogo, (v) => setState(() => _showLogo = v)),
                _toggle('Show Signature', _showSignature, (v) => setState(() => _showSignature = v)),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _headerCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Header', isDense: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _footerCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Footer', isDense: true),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Configure how diagnostic reports will appear when printed.',
                      style: GoogleFonts.manrope(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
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
}





