import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../routes/routes.dart';
import '../../core/theme.dart';
import '../../models/pc.dart';
import '../../services/pc_api.dart';

class PcScreen extends StatefulWidget {
  const PcScreen({super.key});

  @override
  State<PcScreen> createState() => _PcScreenState();
}

class _PcScreenState extends State<PcScreen> {
  int _selectedIndex = 0;
  List<PC> _pcs = [];
  bool _isLoading = true;
  String? _error;
  final _api = PCApi();

  @override
  void initState() {
    super.initState();
    _fetchPCs();
  }

  Future<void> _fetchPCs() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final pcs = await _api.listPCs();
      setState(() {
        _pcs = pcs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: PcTopNav(
          active: AppRoutes.pcUsers,
          onAddPc: _openAddPcForm,
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildTableCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PC List', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 24, color: AppColors.primary)),
            Text('Overview of Primary Care performance and payments', style: GoogleFonts.manrope(color: Colors.grey.shade600, fontSize: 14)),
          ],
        ),
      ],
    );
  }

  Widget _buildTableCard() {
    if (_isLoading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Text('Error: $_error', style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 10),
              ElevatedButton(onPressed: _fetchPCs, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (_pcs.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No PCs found')));
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 984), // 1024 - (20 * 2 padding)
            child: DataTable(
              headingRowHeight: 56,
              dataRowMinHeight: 52,
              dataRowMaxHeight: 52,
              columnSpacing: 24,
              horizontalMargin: 20,
              showCheckboxColumn: false,
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
              columns: [
                DataColumn(label: Text('Code', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: const Color(0xFF64748B)))),
                DataColumn(label: Text('PC Name', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: const Color(0xFF64748B)))),
                DataColumn(label: Text('Phone', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: const Color(0xFF64748B)))),
                DataColumn(label: Text('Address', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: const Color(0xFF64748B)))),
                DataColumn(label: Text('Commission', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: const Color(0xFF64748B)))),
                DataColumn(label: Text('Status', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 13, color: const Color(0xFF64748B)))),
              ],
              rows: List.generate(_pcs.length, (index) {
                final pc = _pcs[index];
                return DataRow(
                  selected: _selectedIndex == index,
                  onSelectChanged: (_) => setState(() => _selectedIndex = index),
                  cells: [
                    DataCell(Text(pc.code, style: GoogleFonts.manrope(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.primary))),
                    DataCell(Text(pc.name, style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 14, color: const Color(0xFF1E293B)))),
                    DataCell(Text(pc.phone, style: GoogleFonts.manrope(fontSize: 13, color: const Color(0xFF475569)))),
                    DataCell(Text(pc.address, style: GoogleFonts.manrope(fontSize: 13, color: const Color(0xFF475569)))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('${pc.commissionPercentage}%', style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.blue.shade700)),
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: pc.status == 'active' ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          pc.status.toUpperCase(),
                          style: GoogleFonts.manrope(
                            color: pc.status == 'active' ? const Color(0xFF166534) : const Color(0xFF991B1B),
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  void _openAddPcForm() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: _PcFormDialog(
            onSave: (pc) {
              setState(() {
                _pcs.insert(0, pc);
              });
            },
          ),
        ),
      ),
    );
  }
}

class PcTopNav extends StatelessWidget implements PreferredSizeWidget {
  const PcTopNav({super.key, required this.active, required this.onAddPc});

  final String active;
  final VoidCallback onAddPc;

  static const _primary = Color(0xFF0F6DDC);
  static const _muted = Color(0xFF64748B);
  static const _height = 60.0;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _height,
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFF),
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1024),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
            child: SizedBox(
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        backgroundColor: Colors.white,
                        foregroundColor: _primary,
                        side: const BorderSide(color: _primary, width: 1.2),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                      label: Text(
                        'Back',
                        style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _navButton('Add PC', Icons.person_add_alt_1, false, onPressed: onAddPc),
                          const SizedBox(width: 10),
                          _navButton('PC List', Icons.people_outlined, true),
                          const SizedBox(width: 10),
                          _navButton('Payments', Icons.payments_outlined, false),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navButton(String label, IconData icon, bool active, {VoidCallback? onPressed}) {
    final color = active ? _primary : _muted;
    return Material(
      color: active ? _primary.withValues(alpha: 0.1) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.montserrat(
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 13,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PcFormDialog extends StatefulWidget {
  const _PcFormDialog({required this.onSave});

  final Function(PC) onSave;

  @override
  State<_PcFormDialog> createState() => _PcFormDialogState();
}

class _PcFormDialogState extends State<_PcFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _commissionCtrl = TextEditingController();
  bool _isSaving = false;
  final _api = PCApi();

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _commissionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        final pcData = {
          'code': _codeCtrl.text.trim().toUpperCase(),
          'name': _nameCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'address': _addressCtrl.text.trim(),
          'commission_percentage': _commissionCtrl.text.trim().isEmpty ? '0' : _commissionCtrl.text.trim(),
          'status': 'active',
        };
        
        final newPc = await _api.createPC(pcData);
        widget.onSave(newPc);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving PC: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add New Primary Care',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 20, color: const Color(0xFF1E293B)),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _inputField('PC Code *', _codeCtrl, Icons.qr_code_rounded, hint: 'e.g. PC-1001')),
                  const SizedBox(width: 16),
                  Expanded(child: _inputField('Comm. %', _commissionCtrl, Icons.percent_rounded, hint: 'e.g. 15')),
                ],
              ),
              const SizedBox(height: 16),
              _inputField('Full Name *', _nameCtrl, Icons.person_rounded, hint: 'e.g. Dr. Sarah Khan'),
              const SizedBox(height: 16),
              _inputField('Phone Number', _phoneCtrl, Icons.phone_android_rounded, hint: 'e.g. 01712-XXXXXX'),
              const SizedBox(height: 16),
              _inputField('Address', _addressCtrl, Icons.location_on_rounded, hint: 'e.g. Banani, Dhaka', maxLines: 2),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _isSaving ? null : _submit,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          'Save Primary Care',
                          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController ctrl, IconData icon, {String? hint, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13, color: const Color(0xFF64748B)),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          style: GoogleFonts.manrope(fontWeight: FontWeight.w600, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.manrope(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(icon, size: 20, color: AppColors.primary.withValues(alpha: 0.6)),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          validator: (v) => (label.contains('*') && (v == null || v.isEmpty)) ? 'Required' : null,
        ),
      ],
    );
  }
}

