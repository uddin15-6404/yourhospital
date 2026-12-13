import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
import '../../models/lab_collection_kit.dart';
// import '../../services/lab_collection_kit_api.dart';

class ConfigCollectionKitScreen extends StatefulWidget {
  const ConfigCollectionKitScreen({super.key});

  @override
  State<ConfigCollectionKitScreen> createState() =>
      _ConfigCollectionKitScreenState();
}

class _ConfigCollectionKitScreenState extends State<ConfigCollectionKitScreen> {
  final List<LabCollectionKit> _kits = [
    LabCollectionKit(
      id: 1,
      pcode: 'KIT-RED-01',
      name: 'Red Top Vacuum Tube',
      color: 'Red',
      charge: 50,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    LabCollectionKit(
      id: 2,
      pcode: 'KIT-BLUE-01',
      name: 'Blue Top (Sodium Citrate)',
      color: 'Blue',
      charge: 60,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    LabCollectionKit(
      id: 3,
      pcode: 'KIT-YEL-01',
      name: 'Yellow Top (SST)',
      color: 'Yellow',
      charge: 55,
      status: 'inactive',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    LabCollectionKit(
      id: 4,
      pcode: 'KIT-PUR-01',
      name: 'Purple Top (EDTA)',
      color: 'Purple',
      charge: 50,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];

  @override
  void initState() {
    super.initState();
  }

  Future<void> _createKit(Map<String, dynamic> data) async {
    setState(() {
      _kits.add(
        LabCollectionKit(
          id: _kits.length + 1,
          pcode: data['pcode'],
          name: data['name'],
          color: data['color'],
          charge: data['charge'],
          status: data['status'],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Collection kit created successfully')),
      );
    }
  }

  Future<void> _updateKit(int id, Map<String, dynamic> data) async {
    setState(() {
      final index = _kits.indexWhere((k) => k.id == id);
      if (index != -1) {
        final old = _kits[index];
        _kits[index] = LabCollectionKit(
          id: old.id,
          pcode: data['pcode'] ?? old.pcode,
          name: data['name'] ?? old.name,
          color: data['color'] ?? old.color,
          charge: data['charge'] ?? old.charge,
          status: data['status'] ?? old.status,
          createdAt: old.createdAt,
          updatedAt: DateTime.now(),
        );
      }
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Collection kit updated successfully')),
      );
    }
  }

  @override
  void dispose() {
    super.dispose();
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
                    'Collection Kit Settings',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Manage lab collection tubes, containers and charges',
                    style: GoogleFonts.manrope(
                      color: const Color(0xFF64748B),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 2),
              ElevatedButton.icon(
                onPressed: () => _showKitDialog(),
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Add New Kit',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F6FED),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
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
                          Icons.biotech_outlined,
                          color: Color(0xFF2F6FED),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Collection Kits',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: const Color(0xFF2F6FED),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildKitTable(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKitTable() {
    if (_kits.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.biotech_outlined,
                size: 48,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'No collection kits found',
                style: GoogleFonts.manrope(
                  color: Colors.grey.shade500,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Header
        Container(
          color: const Color(0xFF87CEFF),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'KIT NAME',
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
                  'CODE',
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
                  'COLOR',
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
                  'CHARGE',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(
                width: 80,
                child: Center(
                  child: Text(
                    'STATUS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 50),
            ],
          ),
        ),
        // Rows
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _kits.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final kit = _kits[index];
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      kit.name,
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      kit.pcode,
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: const Color(0xFF4A5568),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _parseColor(kit.color),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          kit.color,
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: const Color(0xFF4A5568),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${kit.charge} BDT',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF2F6FED),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Center(
                      child: Icon(
                        kit.status == 'active'
                            ? Icons.check_circle
                            : Icons.cancel_outlined,
                        color: kit.status == 'active'
                            ? const Color(0xFF59A174)
                            : Colors.red,
                        size: 20,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    child: PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert,
                        size: 20,
                        color: Color(0xFF64748B),
                      ),
                      padding: EdgeInsets.zero,
                      onSelected: (value) {
                        if (value == 'status') {
                          _updateKit(kit.id, {
                            'status': kit.status == 'active'
                                ? 'inactive'
                                : 'active',
                          });
                        } else if (value == 'edit') {
                          _showKitDialog(kit: kit);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: Colors.grey.shade700,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Edit',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'status',
                          child: Row(
                            children: [
                              Icon(
                                kit.status == 'active'
                                    ? Icons.block_outlined
                                    : Icons.check_circle_outline,
                                size: 18,
                                color: kit.status == 'active'
                                    ? Colors.orange.shade700
                                    : Colors.green.shade700,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                kit.status == 'active' ? 'Inactive' : 'Active',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: kit.status == 'active'
                                      ? Colors.orange.shade700
                                      : Colors.green.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Color _parseColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'yellow':
        return Colors.yellow;
      case 'purple':
        return Colors.purple;
      case 'green':
        return Colors.green;
      case 'grey':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  void _showKitDialog({LabCollectionKit? kit}) {
    final nameCtrl = TextEditingController(text: kit?.name ?? '');
    final pcodeCtrl = TextEditingController(text: kit?.pcode ?? '');
    final colorCtrl = TextEditingController(text: kit?.color ?? '');
    final chargeCtrl = TextEditingController(
      text: kit?.charge.toString() ?? '0',
    );
    String status = kit?.status ?? 'active';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            kit == null ? 'Add New Kit' : 'Edit Collection Kit',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 450,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInputField('Kit Name', nameCtrl),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildInputField('P-Code', pcodeCtrl)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildInputField('Color', colorCtrl)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildInputField(
                  'Collection Charge (BDT)',
                  chargeCtrl,
                  isNumeric: true,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Active Status',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: status == 'active',
                      onChanged: (val) => setDialogState(
                        () => status = val ? 'active' : 'inactive',
                      ),
                      activeThumbColor: const Color(0xFF2F6FED),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2F6FED),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                if (nameCtrl.text.isNotEmpty && pcodeCtrl.text.isNotEmpty) {
                  final data = {
                    'name': nameCtrl.text,
                    'pcode': pcodeCtrl.text,
                    'color': colorCtrl.text,
                    'charge': int.tryParse(chargeCtrl.text) ?? 0,
                    'status': status,
                  };
                  if (kit == null) {
                    _createKit(data);
                  } else {
                    _updateKit(kit.id, data);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(
                kit == null ? 'Create' : 'Update',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller, {
    bool isNumeric = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF2F6FED),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          style: const TextStyle(fontSize: 13),
        ),
      ],
    );
  }
}
