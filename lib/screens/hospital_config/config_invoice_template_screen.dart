import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import '../../core/theme.dart';
import '../../routes/routes.dart';

class ConfigInvoiceTemplateScreen extends StatefulWidget {
  const ConfigInvoiceTemplateScreen({super.key});

  @override
  State<ConfigInvoiceTemplateScreen> createState() =>
      _ConfigInvoiceTemplateScreenState();
}

class _ConfigInvoiceTemplateScreenState
    extends State<ConfigInvoiceTemplateScreen> {
  final _searchCtrl = TextEditingController();
  final _templateNameCtrl = TextEditingController();

  final List<Map<String, dynamic>> _templates = [
    {
      'name': 'Diagnostics Standard',
      'type': 'DIAGNOSTICS',
      'pageSize': 'A4',
      'headerHeight': '3.5',
      'footerHeight': '2.0',
      'lastUpdated': '2024-05-15',
      'isDefault': true,
      'color': const Color(0xFF2F6FED),
      'backgroundImage': null,
    },
    {
      'name': 'OPD Invoice v2',
      'type': 'OPD',
      'pageSize': 'A5',
      'headerHeight': '3.0',
      'footerHeight': '1.5',
      'lastUpdated': '2024-05-10',
      'isDefault': false,
      'color': const Color(0xFF59A174),
      'backgroundImage': null,
    },
    {
      'name': 'Pharmacy Receipt',
      'type': 'PHARMACY',
      'pageSize': 'POS (80mm)',
      'headerHeight': '1.0',
      'footerHeight': '1.0',
      'lastUpdated': '2024-05-12',
      'isDefault': true,
      'color': const Color(0xFFA159A1),
      'backgroundImage': null,
    },
    {
      'name': 'Consultation Standard',
      'type': 'CONSULTATION',
      'pageSize': 'A4',
      'headerHeight': '4.5',
      'footerHeight': '2.5',
      'lastUpdated': '2024-05-01',
      'isDefault': true,
      'color': const Color(0xFFE85B61),
      'backgroundImage': null,
    },
    {
      'name': 'Admission Bill',
      'type': 'ADMISSION',
      'pageSize': 'A4',
      'headerHeight': '3.5',
      'footerHeight': '2.0',
      'lastUpdated': '2024-04-25',
      'isDefault': true,
      'color': const Color(0xFFE3A500),
      'backgroundImage': null,
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _templateNameCtrl.dispose();
    super.dispose();
  }

  void _showAddTemplateDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _TemplateFormDialog(
        onTemplateSaved:
            (name, type, pageSize, headerHeight, footerHeight, imagePath) {
              setState(() {
                _templates.add({
                  'name': name,
                  'type': type,
                  'pageSize': pageSize,
                  'headerHeight': headerHeight,
                  'footerHeight': footerHeight,
                  'backgroundImage': imagePath,
                  'lastUpdated': DateTime.now().toString().split(' ')[0],
                  'isDefault': false,
                  'color': Colors.blueGrey,
                });
              });
            },
      ),
    );
  }

  void _showEditTemplateDialog(Map<String, dynamic> template, int index) {
    showDialog(
      context: context,
      builder: (ctx) => _TemplateFormDialog(
        template: template,
        onTemplateSaved:
            (name, type, pageSize, headerHeight, footerHeight, imagePath) {
              setState(() {
                _templates[index] = {
                  ..._templates[index],
                  'name': name,
                  'type': type,
                  'pageSize': pageSize,
                  'headerHeight': headerHeight,
                  'footerHeight': footerHeight,
                  'backgroundImage': imagePath,
                  'lastUpdated': DateTime.now().toString().split(' ')[0],
                };
              });
            },
      ),
    );
  }

  void _setAsDefault(int index) {
    final selectedType = _templates[index]['type'];
    setState(() {
      for (var i = 0; i < _templates.length; i++) {
        if (_templates[i]['type'] == selectedType) {
          _templates[i]['isDefault'] = (i == index);
        }
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${_templates[index]['name']} set as default for $selectedType',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2F6FED),
      ),
    );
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
                    'Invoice Templates',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Manage and customize billing invoice layouts',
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F6FED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _showAddTemplateDialog,
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Add New Template',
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
                          Icons.description_outlined,
                          color: Color(0xFF2F6FED),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Available Templates',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: const Color(0xFF2F6FED),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 250,
                          height: 40,
                          child: TextField(
                            controller: _searchCtrl,
                            textAlignVertical: TextAlignVertical.center,
                            decoration: InputDecoration(
                              hintText: 'Search template...',
                              hintStyle: GoogleFonts.manrope(
                                color: const Color(0xFF94A3B8),
                                fontSize: 13,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                size: 18,
                                color: Color(0xFF94A3B8),
                              ),
                              isDense: true,
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFF2F6FED),
                                  width: 1.5,
                                ),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildTemplateTable(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateTable() {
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
                  'TEMPLATE NAME',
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
                  'HEADER HEIGHT',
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
                  'FOOTER HEIGHT',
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
                  'PAGE SIZE',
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
                  'LAST UPDATED',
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
                    'DEFAULT',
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
        // Table Body
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _templates.length,
          separatorBuilder: (context, index) =>
              const Divider(height: 1, color: Color(0xFFEDF2F7)),
          itemBuilder: (context, index) {
            final template = _templates[index];
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              decoration: BoxDecoration(
                color: index % 2 == 1 ? const Color(0xFFF7FAFC) : Colors.white,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: template['color'].withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.article_outlined,
                            color: template['color'],
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              template['name'],
                              style: GoogleFonts.manrope(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${template['headerHeight']} cm',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${template['footerHeight']} cm',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      template['pageSize'],
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      template['lastUpdated'],
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Center(
                      child: template['isDefault']
                          ? const Icon(
                              Icons.check_circle,
                              color: Color(0xFF59A174),
                              size: 20,
                            )
                          : const Icon(
                              Icons.circle_outlined,
                              color: Color(0xFFCBD5E1),
                              size: 20,
                            ),
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    child: PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.more_vert,
                        color: Color(0xFF94A3B8),
                        size: 20,
                      ),
                      onSelected: (value) {
                        if (value == 'edit') {
                          _showEditTemplateDialog(template, index);
                        } else if (value == 'default') {
                          _setAsDefault(index);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'default',
                          child: Row(
                            children: [
                              Icon(Icons.star_outline, size: 18),
                              SizedBox(width: 8),
                              Text('Set as Default'),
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
}

class _TemplateFormDialog extends StatefulWidget {
  final Map<String, dynamic>? template;
  final Function(String, String, String, String, String, String?)
  onTemplateSaved;

  const _TemplateFormDialog({this.template, required this.onTemplateSaved});

  @override
  State<_TemplateFormDialog> createState() => _TemplateFormDialogState();
}

class _TemplateFormDialogState extends State<_TemplateFormDialog> {
  final _nameCtrl = TextEditingController();
  final _headerHeightCtrl = TextEditingController();
  final _footerHeightCtrl = TextEditingController();
  late String _selectedType;
  late String _selectedPageSize;
  File? _selectedFile;

  @override
  void initState() {
    super.initState();
    if (widget.template != null) {
      _nameCtrl.text = widget.template!['name'];
      _headerHeightCtrl.text = widget.template!['headerHeight'];
      _footerHeightCtrl.text = widget.template!['footerHeight'];
      _selectedType = widget.template!['type'];
      _selectedPageSize = widget.template!['pageSize'];
      if (widget.template!['backgroundImage'] != null) {
        _selectedFile = File(widget.template!['backgroundImage']);
      }
    } else {
      _headerHeightCtrl.text = '3.5';
      _footerHeightCtrl.text = '2.0';
      _selectedType = 'DIAGNOSTICS';
      _selectedPageSize = 'A4';
    }

    // Add listeners for live preview
    _nameCtrl.addListener(() => setState(() {}));
    _headerHeightCtrl.addListener(() => setState(() {}));
    _footerHeightCtrl.addListener(() => setState(() {}));
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _headerHeightCtrl.dispose();
    _footerHeightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.template != null;
    final double headerHeight = double.tryParse(_headerHeightCtrl.text) ?? 0;
    final double footerHeight = double.tryParse(_footerHeightCtrl.text) ?? 0;

    double paperAspectRatio = 210 / 297; // A4 default
    if (_selectedPageSize == 'A5') paperAspectRatio = 148 / 210;
    if (_selectedPageSize.contains('POS')) paperAspectRatio = 80 / 200;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        isEditing ? 'Edit Template' : 'Add New Template',
        style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 900,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Side: Form Fields
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInputField('Template Name', _nameCtrl),
                    const SizedBox(height: 16),
                    _buildDropdownField(
                      'Template Type',
                      _selectedType,
                      [
                        'DIAGNOSTICS',
                        'OPD',
                        'CONSULTATION',
                        'PHARMACY',
                        'ADMISSION',
                      ],
                      (v) {
                        if (v != null) setState(() => _selectedType = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            'Header Height (cm)',
                            _headerHeightCtrl,
                            isNumeric: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildInputField(
                            'Footer Height (cm)',
                            _footerHeightCtrl,
                            isNumeric: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildDropdownField(
                      'Page Size',
                      _selectedPageSize,
                      ['A4', 'A5', 'POS (80mm)', 'POS (58mm)'],
                      (v) {
                        if (v != null) setState(() => _selectedPageSize = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          if (_selectedFile != null)
                            Container(
                              height: 100,
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  _selectedFile!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) =>
                                      const Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          color: Colors.red,
                                        ),
                                      ),
                                ),
                              ),
                            )
                          else
                            const Icon(
                              Icons.cloud_upload_outlined,
                              size: 32,
                              color: Color(0xFF2F6FED),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            _selectedFile != null
                                ? _selectedFile!.path
                                      .split(Platform.pathSeparator)
                                      .last
                                : (isEditing
                                      ? 'Change Background Image'
                                      : 'Upload Background Image'),
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'JPG, PNG (Max 2MB)',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _pickFile,
                                icon: const Icon(
                                  Icons.file_upload_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  _selectedFile != null ? 'Change' : 'Select',
                                ),
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                              if (_selectedFile != null) ...[
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      setState(() => _selectedFile = null),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 16,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    'Remove',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.red),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 32),
            // Right Side: Live Preview
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.visibility_outlined,
                        size: 18,
                        color: Color(0xFF2F6FED),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Live Preview',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: const Color(0xFF2F6FED),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (widget.template?['isDefault'] ?? false)
                              ? const Color(0xFF59A174).withValues(alpha: 0.1)
                              : Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              (widget.template?['isDefault'] ?? false)
                                  ? Icons.check_circle
                                  : Icons.info_outline,
                              size: 14,
                              color: (widget.template?['isDefault'] ?? false)
                                  ? const Color(0xFF59A174)
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              (widget.template?['isDefault'] ?? false)
                                  ? 'CURRENT DEFAULT'
                                  : 'NOT DEFAULT',
                              style: GoogleFonts.manrope(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: (widget.template?['isDefault'] ?? false)
                                    ? const Color(0xFF59A174)
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 350,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: AspectRatio(
                          aspectRatio: paperAspectRatio,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              double totalCm = _selectedPageSize == 'A5'
                                  ? 21.0
                                  : 29.7;
                              if (_selectedPageSize.contains('POS')) {
                                totalCm = 20.0;
                              }

                              final hRatio = headerHeight / totalCm;
                              final fRatio = footerHeight / totalCm;

                              return Stack(
                                children: [
                                  // Background Image
                                  if (_selectedFile != null)
                                    Positioned.fill(
                                      child: Opacity(
                                        opacity: 0.3,
                                        child: Image.file(
                                          _selectedFile!,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    )
                                  else
                                    Positioned.fill(
                                      child: Container(
                                        color: const Color(0xFFF8FAFC),
                                        child: Center(
                                          child: Icon(
                                            Icons.image_outlined,
                                            size: 40,
                                            color: Colors.grey.shade200,
                                          ),
                                        ),
                                      ),
                                    ),

                                  // Header Boundary
                                  Positioned(
                                    top: constraints.maxHeight * hRatio,
                                    left: 0,
                                    right: 0,
                                    child: Column(
                                      children: [
                                        Container(
                                          height: 1.5,
                                          color: Colors.red.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                        Text(
                                          '${headerHeight}cm Header',
                                          style: GoogleFonts.manrope(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Footer Boundary
                                  Positioned(
                                    bottom: constraints.maxHeight * fRatio,
                                    left: 0,
                                    right: 0,
                                    child: Column(
                                      children: [
                                        Text(
                                          '${footerHeight}cm Footer',
                                          style: GoogleFonts.manrope(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.red,
                                          ),
                                        ),
                                        Container(
                                          height: 1.5,
                                          color: Colors.red.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Areas
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    height: constraints.maxHeight * hRatio,
                                    child: Container(
                                      color: Colors.blue.withValues(
                                        alpha: 0.03,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'HEADER',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.blue.withValues(
                                              alpha: 0.2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    height: constraints.maxHeight * fRatio,
                                    child: Container(
                                      color: Colors.blue.withValues(
                                        alpha: 0.03,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'FOOTER',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.blue.withValues(
                                              alpha: 0.2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Content Mockup
                                  Positioned(
                                    top: constraints.maxHeight * hRatio + 20,
                                    left: 20,
                                    right: 20,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _nameCtrl.text.isEmpty
                                              ? 'Template Name'
                                              : _nameCtrl.text,
                                          style: GoogleFonts.montserrat(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                            color: const Color(0xFF1E293B),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _selectedType,
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 10,
                                            color: const Color(0xFF64748B),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        ...List.generate(
                                          8,
                                          (i) => Container(
                                            margin: const EdgeInsets.only(
                                              bottom: 8,
                                            ),
                                            height: 6,
                                            width: i % 3 == 0
                                                ? double.infinity
                                                : 150,
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      (widget.template?['isDefault'] ?? false)
                          ? 'Note: This template is currently active for ${widget.template?['type'] ?? _selectedType} invoice print.'
                          : 'Note: This template is not currently active for ${widget.template?['type'] ?? _selectedType} invoice print.',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        color: (widget.template?['isDefault'] ?? false)
                            ? const Color(0xFF59A174)
                            : const Color(0xFFE85B61),
                      ),
                    ),
                  ),
                ],
              ),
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: () {
            if (_nameCtrl.text.isNotEmpty) {
              widget.onTemplateSaved(
                _nameCtrl.text,
                _selectedType,
                _selectedPageSize,
                _headerHeightCtrl.text,
                _footerHeightCtrl.text,
                _selectedFile?.path,
              );
              Navigator.pop(context);
            }
          },
          child: Text(
            isEditing ? 'Save Changes' : 'Create Template',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
          ),
        ),
      ],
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
        CallbackShortcuts(
          bindings: isNumeric
              ? {
                  const SingleActivator(LogicalKeyboardKey.arrowUp): () {
                    final val = double.tryParse(controller.text) ?? 0.0;
                    controller.text = (val + 0.1).toStringAsFixed(2);
                  },
                  const SingleActivator(LogicalKeyboardKey.arrowDown): () {
                    final val = double.tryParse(controller.text) ?? 0.0;
                    if (val >= 0.1) {
                      controller.text = (val - 0.1).toStringAsFixed(2);
                    }
                  },
                }
              : {},
          child: TextField(
            controller: controller,
            keyboardType: isNumeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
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
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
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
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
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
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
