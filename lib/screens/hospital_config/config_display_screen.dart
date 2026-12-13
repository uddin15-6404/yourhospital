import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
class ConfigDisplayScreen extends StatefulWidget {
  const ConfigDisplayScreen({super.key});

  @override
  State<ConfigDisplayScreen> createState() => _ConfigDisplayScreenState();
}

class _ConfigDisplayScreenState extends State<ConfigDisplayScreen> {
  bool _showLogo = true;
  bool _showHeader = true;
  bool _showFooter = true;
  bool _showWatermark = false;

  final _headerCtrl = TextEditingController(text: 'Hospital Name\nAddress Line\nPhone: 017XXXXXXX');
  final _footerCtrl = TextEditingController(text: 'Thank you for choosing us.');
  final _watermarkCtrl = TextEditingController(text: 'PAID');

  @override
  void dispose() {
    _headerCtrl.dispose();
    _footerCtrl.dispose();
    _watermarkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pushReplacementNamed(AppRoutes.config),
        ),
        title: const Text('Back'),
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
        Text('Config · Display Settings',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
        const SizedBox(width: 12),
        Text('(keyboard: Enter = Next Field, Tab = Next, Shift+Tab = Previous)',
            style: GoogleFonts.manrope(color: Colors.red.shade700, fontWeight: FontWeight.w700, fontSize: 12)),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.save_alt_outlined, size: 18),
          label: const Text('Save Settings'),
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
            Text('Invoice & Report Display', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _toggle('Show Logo', _showLogo, (v) => setState(() => _showLogo = v)),
                _toggle('Show Header', _showHeader, (v) => setState(() => _showHeader = v)),
                _toggle('Show Footer', _showFooter, (v) => setState(() => _showFooter = v)),
                _toggle('Show Watermark', _showWatermark, (v) => setState(() => _showWatermark = v)),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _headerCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Header Text', isDense: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _footerCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Footer Text', isDense: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _watermarkCtrl,
              decoration: const InputDecoration(labelText: 'Watermark Text', isDense: true),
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
                  const Icon(Icons.visibility_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'These options control what appears on printed invoices and reports.',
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
}





