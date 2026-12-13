import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';

class ConfigHeadOfAccountScreen extends StatefulWidget {
  const ConfigHeadOfAccountScreen({super.key});

  @override
  State<ConfigHeadOfAccountScreen> createState() =>
      _ConfigHeadOfAccountScreenState();
}

class _ConfigHeadOfAccountScreenState extends State<ConfigHeadOfAccountScreen> {
  final Map<int, String> _types = {1: 'Income', 2: 'Expense'};

  final List<Map<String, dynamic>> _heads = [
    {
      'id': 1,
      'code': '30000012',
      'name': 'Opening Balance',
      'type': 1,
      'parent_id': 3,
      'account_level': 4,
      'active': true,
    },
    {
      'id': 2,
      'code': '31000000',
      'name': 'Operating Income',
      'type': 1,
      'parent_id': null,
      'account_level': 1,
      'active': true,
    },
    {
      'id': 3,
      'code': '31010000',
      'name': 'Income From Hospital Activities',
      'type': 1,
      'parent_id': 2,
      'account_level': 2,
      'active': true,
    },
    {
      'id': 4,
      'code': '31010100',
      'name': 'Income From Hospital Activities',
      'type': 1,
      'parent_id': 3,
      'account_level': 3,
      'active': true,
    },
    {
      'id': 5,
      'code': '31010101',
      'name': 'All Receive Income from Hospital Activities',
      'type': 1,
      'parent_id': 4,
      'account_level': 4,
      'active': true,
    },
    {
      'id': 6,
      'code': '31010103',
      'name': 'Eng. Muakhair Hossain',
      'type': 1,
      'parent_id': 4,
      'account_level': 4,
      'active': true,
    },
    {
      'id': 7,
      'code': '41000000',
      'name': 'OPERATING EXPENSES',
      'type': 2,
      'parent_id': null,
      'account_level': 1,
      'active': true,
    },
    {
      'id': 8,
      'code': '41010000',
      'name': 'Administrative Expenses',
      'type': 2,
      'parent_id': 7,
      'account_level': 2,
      'active': true,
    },
    {
      'id': 9,
      'code': '41010100',
      'name': 'All Village Director Honorium',
      'type': 2,
      'parent_id': 8,
      'account_level': 3,
      'active': true,
    },
    {
      'id': 10,
      'code': '41010101',
      'name': 'Director Honorium',
      'type': 2,
      'parent_id': 9,
      'account_level': 4,
      'active': true,
    },
    {
      'id': 11,
      'code': '41010200',
      'name': 'Salary',
      'type': 2,
      'parent_id': 8,
      'account_level': 3,
      'active': true,
    },
  ];

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final Map<String, dynamic> item = _heads.removeAt(oldIndex);
      _heads.insert(newIndex, item);
    });
  }

  void _toggleAccountStatus(Map<String, dynamic> head) {
    setState(() {
      head['active'] = !head['active'];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Account status updated successfully'),
        backgroundColor: head['active'] ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _deleteAccount(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete this account head?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _heads.removeWhere((s) => s['id'] == id);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account head deleted successfully')),
        );
      }
    }
  }

  void _showAccountDialog({Map<String, dynamic>? head}) {
    final nameCtrl = TextEditingController(text: head?['name'] ?? '');
    final codeCtrl = TextEditingController(text: head?['code'] ?? '');
    int? selectedType = head?['type'];
    int? selectedLevel = head?['account_level'] ?? 1;
    int? selectedParent = head?['parent_id'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            head == null ? 'Add New Account Head' : 'Edit Account Head',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputField('Account Name', nameCtrl),
                  const SizedBox(height: 12),
                  _buildInputField('Code', codeCtrl),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownField<int>(
                          'Type',
                          selectedType,
                          _types,
                          (val) => setDialogState(() => selectedType = val),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDropdownField<int>(
                          'Level',
                          selectedLevel,
                          {
                            1: 'Level 1',
                            2: 'Level 2',
                            3: 'Level 3',
                            4: 'Level 4',
                          },
                          (val) => setDialogState(() {
                            selectedLevel = val;
                            selectedParent = null;
                          }),
                        ),
                      ),
                    ],
                  ),
                  if (selectedLevel! > 1) ...[
                    const SizedBox(height: 12),
                    _buildDropdownField<int>(
                      'Parent Account',
                      selectedParent,
                      {
                        for (var h in _heads.where(
                          (h) => h['account_level'] == selectedLevel! - 1,
                        ))
                          h['id']: '${h['code']} - ${h['name']}',
                      },
                      (val) => setDialogState(() => selectedParent = val),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancel',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2F6FED),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (nameCtrl.text.isEmpty ||
                    codeCtrl.text.isEmpty ||
                    selectedType == null) {
                  return;
                }

                setState(() {
                  if (head == null) {
                    _heads.add({
                      'id': DateTime.now().millisecondsSinceEpoch,
                      'name': nameCtrl.text,
                      'code': codeCtrl.text,
                      'type': selectedType,
                      'account_level': selectedLevel,
                      'parent_id': selectedParent,
                      'active': true,
                    });
                  } else {
                    head['name'] = nameCtrl.text;
                    head['code'] = codeCtrl.text;
                    head['type'] = selectedType;
                    head['account_level'] = selectedLevel;
                    head['parent_id'] = selectedParent;
                  }
                });
                Navigator.pop(ctx);
              },
              child: Text(
                head == null ? 'Add Account' : 'Save Changes',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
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
              horizontal: 14,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField<T>(
    String label,
    T? value,
    Map<T, String> items,
    void Function(T?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              hint: Text(
                'Select',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  color: const Color(0xFF94A3B8),
                ),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF64748B),
              ),
              items: items.entries.map((entry) {
                return DropdownMenuItem<T>(
                  value: entry.key,
                  child: Text(
                    entry.value,
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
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
                    'Head of Account Settings',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Configure account hierarchy, income and expenses',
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
                onPressed: () => _showAccountDialog(),
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Add New Account',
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
            constraints: const BoxConstraints(maxWidth: 1300),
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
                children: [_buildAccountTable()],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountTable() {
    return Column(
      children: [
        // Header
        Container(
          color: const Color(0xFF87CEFF),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          child: Row(
            children: [
              const SizedBox(width: 40), // Space for drag handle
              SizedBox(
                width: 150,
                child: Row(
                  children: [
                    const Icon(Icons.tag, size: 14, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      'CODE',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Row(
                  children: [
                    const Icon(
                      Icons.trending_up,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'NAME',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_offer,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'TYPE',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_tree,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'PARENT',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 50), // For action menu
            ],
          ),
        ),
        // Reorderable List
        Theme(
          data: Theme.of(context).copyWith(
            canvasColor: Colors.white,
            shadowColor: Colors.black.withValues(alpha: 0.1),
          ),
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _heads.length,
            onReorder: _onReorder,
            itemBuilder: (context, index) {
              final head = _heads[index];
              final parent = head['parent_id'] != null
                  ? _heads.firstWhere(
                      (h) => h['id'] == head['parent_id'],
                      orElse: () => {},
                    )
                  : null;

              return Container(
                key: ValueKey(head['id']),
                padding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 24,
                ),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
                ),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: index,
                      child: const Padding(
                        padding: EdgeInsets.only(right: 16),
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          size: 20,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: Row(
                        children: [
                          Text(
                            head['code'],
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: const Color(0xFF2F6FED),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(L${head['account_level']})',
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: (head['account_level'] - 1) * 24.0,
                        ),
                        child: Text(
                          head['name'],
                          style: GoogleFonts.manrope(
                            fontWeight: head['account_level'] == 1
                                ? FontWeight.w800
                                : FontWeight.w600,
                            fontSize: head['account_level'] == 1 ? 15 : 14,
                            color: head['account_level'] == 1
                                ? const Color(0xFF0F172A)
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                    Expanded(flex: 2, child: _buildTypeBadge(head['type'])),
                    Expanded(
                      flex: 3,
                      child: Text(
                        parent != null && parent.isNotEmpty
                            ? '${parent['code']} - ${parent['name']}'
                            : '-',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 50,
                      child: PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          size: 16,
                          color: Color(0xFF64748B),
                        ),
                        padding: EdgeInsets.zero,
                        onSelected: (value) {
                          if (value == 'edit') {
                            _showAccountDialog(head: head);
                          } else if (value == 'status') {
                            _toggleAccountStatus(head);
                          } else if (value == 'delete') {
                            _deleteAccount(head['id']);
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
                                  (head['active'])
                                      ? Icons.toggle_off_outlined
                                      : Icons.toggle_on_outlined,
                                  size: 18,
                                  color: (head['active'])
                                      ? Colors.red
                                      : Colors.green,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  (head['active']) ? 'Deactivate' : 'Activate',
                                  style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: (head['active'])
                                        ? Colors.red
                                        : Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: Colors.red,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Delete',
                                  style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Colors.red,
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
        ),
      ],
    );
  }

  Widget _buildTypeBadge(int type) {
    final isIncome = type == 1;
    final color = isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isIncome ? 'Income' : 'Expense',
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
