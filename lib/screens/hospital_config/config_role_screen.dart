import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';

class ConfigRoleScreen extends StatefulWidget {
  const ConfigRoleScreen({super.key});

  @override
  State<ConfigRoleScreen> createState() => _ConfigRoleScreenState();
}

class _ConfigRoleScreenState extends State<ConfigRoleScreen> {
  final _roleNameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  final _roles = <Map<String, dynamic>>[
    {
      'name': 'Super Admin',
      'desc': 'Has full access to all modules and settings.',
      'users': 1,
      'icon': Icons.verified_user,
      'color': const Color(0xFF2F6FED),
    },
    {
      'name': 'Admin',
      'desc': 'General administrative access.',
      'users': 3,
      'icon': Icons.person,
      'color': const Color(0xFF59A174),
    },
    {
      'name': 'Doctor',
      'desc': 'Clinical and patient consultation access.',
      'users': 12,
      'icon': Icons.medical_services_outlined,
      'color': const Color(0xFFA159A1),
    },
    {
      'name': 'Nurse',
      'desc': 'Patient care and ward management.',
      'users': 8,
      'icon': Icons.star_border,
      'color': const Color(0xFFE85B61),
    },
    {
      'name': 'Receptionist',
      'desc': 'Billing and appointment scheduling.',
      'users': 5,
      'icon': Icons.person_outline,
      'color': const Color(0xFFE3A500),
    },
    {
      'name': 'Pharmacist',
      'desc': 'Pharmacy sales & inventory.',
      'users': 4,
      'icon': Icons.medication_outlined,
      'color': const Color(0xFF59A1A1),
    },
    {
      'name': 'Accountant',
      'desc': 'Financial accounts and payroll.',
      'users': 2,
      'icon': Icons.calculate_outlined,
      'color': const Color(0xFFA1A159),
    },
  ];

  final Map<String, List<Map<String, dynamic>>> _permissionGroups = {
    'Dashboard': [
      {'name': 'View Dashboard', 'slug': 'dashboard.view'},
    ],
    'Patient Management': [
      {'name': 'View Patients', 'slug': 'patients.view'},
      {'name': 'Add Patient', 'slug': 'patients.add'},
      {'name': 'Edit Patient', 'slug': 'patients.edit'},
      {'name': 'Delete Patient', 'slug': 'patients.delete'},
    ],
    'Appointment': [
      {'name': 'View Appointments', 'slug': 'appointments.view'},
      {'name': 'Add Appointment', 'slug': 'appointments.add'},
      {'name': 'Edit Appointment', 'slug': 'appointments.edit'},
      {'name': 'Delete Appointment', 'slug': 'appointments.delete'},
    ],
    'Doctor Management': [
      {'name': 'View Doctors', 'slug': 'doctors.view'},
      {'name': 'Add Doctor', 'slug': 'doctors.add'},
      {'name': 'Edit Doctor', 'slug': 'doctors.edit'},
      {'name': 'Delete Doctor', 'slug': 'doctors.delete'},
    ],
    'Billing': [
      {'name': 'View Billing', 'slug': 'billing.view'},
      {'name': 'Create Invoice', 'slug': 'billing.create'},
      {'name': 'Edit Invoice', 'slug': 'billing.edit'},
      {'name': 'Delete Invoice', 'slug': 'billing.delete'},
    ],
    'Reports': [
      {'name': 'View Reports', 'slug': 'reports.view'},
      {'name': 'Export Reports', 'slug': 'reports.export'},
    ],
    'Pharmacy': [
      {'name': 'View Medicines', 'slug': 'pharmacy.view'},
      {'name': 'Add Medicine', 'slug': 'pharmacy.add'},
      {'name': 'Edit Medicine', 'slug': 'pharmacy.edit'},
      {'name': 'Delete Medicine', 'slug': 'pharmacy.delete'},
    ],
    'User Management': [
      {'name': 'View Users', 'slug': 'users.view'},
      {'name': 'Add User', 'slug': 'users.add'},
      {'name': 'Edit User', 'slug': 'users.edit'},
      {'name': 'Delete User', 'slug': 'users.delete'},
    ],
    'Settings': [
      {'name': 'View Settings', 'slug': 'settings.view'},
      {'name': 'Update Settings', 'slug': 'settings.update'},
    ],
  };

  final _selectedPerms = <String>{};
  int _selectedRoleIndex = 0;
  bool _selectAll = false;

  final List<IconData> _availableIcons = [
    Icons.verified_user_outlined, // Super Admin
    Icons.admin_panel_settings_outlined, // Admin
    Icons.medical_services_outlined, // Doctor
    Icons.star_outline, // Nurse
    Icons.medication_outlined, // Pharmacist
    Icons.calculate_outlined, // Accountant
    Icons.science_outlined, // Lab Incharge
    Icons.biotech_outlined, // Lab Tech
    Icons.support_agent_outlined, // Receptionist
    Icons.person_outline, // General Staff
    Icons.badge_outlined, // HR
    Icons.local_hospital_outlined, // Emergency / Management
    Icons.healing_outlined, // Patient Care
    Icons.psychology_outlined, // Specialist
    Icons.assignment_ind_outlined, // Registration
    Icons.hotel_outlined, // Ward Management
    Icons.computer_outlined, // PC Users
    Icons.security_outlined, // Security
  ];

  final List<Color> _availableColors = [
    const Color(0xFF2F6FED), // Blue
    const Color(0xFF59A174), // Green
    const Color(0xFFA159A1), // Purple
    const Color(0xFFE85B61), // Red
    const Color(0xFFE3A500), // Yellow
    const Color(0xFF59A1A1), // Teal
    const Color(0xFFA1A159), // Olive
    Colors.blueGrey,
    Colors.indigo,
    Colors.deepOrange,
  ];

  @override
  void initState() {
    super.initState();
    _loadRole(0);
  }

  @override
  void dispose() {
    _roleNameCtrl.dispose();
    _descriptionCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadRole(int index) {
    if (index < 0 || index >= _roles.length) return;
    setState(() {
      _selectedRoleIndex = index;
      final role = _roles[index];
      _roleNameCtrl.text = role['name'];
      _descriptionCtrl.text = role['desc'] ?? '';
      _selectedPerms.clear();
      // Mock loading permissions
      if (index == 0) {
        for (var group in _permissionGroups.values) {
          for (var perm in group) {
            _selectedPerms.add(perm['slug']);
          }
        }
        _selectAll = true;
      } else {
        _selectAll = false;
      }
    });
  }

  void _toggleSelectAll(bool? value) {
    setState(() {
      _selectAll = value ?? false;
      if (_selectAll) {
        for (var group in _permissionGroups.values) {
          for (var perm in group) {
            _selectedPerms.add(perm['slug']);
          }
        }
      } else {
        _selectedPerms.clear();
      }
    });
  }

  void _togglePerm(String slug) {
    setState(() {
      if (_selectedPerms.contains(slug)) {
        _selectedPerms.remove(slug);
        _selectAll = false;
      } else {
        _selectedPerms.add(slug);
        // Check if all are selected
        int totalPerms = 0;
        for (var group in _permissionGroups.values) {
          totalPerms += group.length;
        }
        if (_selectedPerms.length == totalPerms) {
          _selectAll = true;
        }
      }
    });
  }

  void _showAddRoleDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _AddRoleDialog(
        onRoleCreated: (name, desc) {
          setState(() {
            _roles.add({
              'name': name,
              'desc': desc,
              'users': 0,
              'icon': Icons.person_outline,
              'color': Colors.blueGrey,
            });
            _loadRole(_roles.length - 1);
          });
        },
        buildInputField: _buildInputField,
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
                    'Role & Permission',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Create and manage roles and their permissions',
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
                onPressed: _showAddRoleDialog,
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Add New Role',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Sidebar - Roles List
            SizedBox(width: 320, child: _buildRolesList()),
            const SizedBox(width: 24),
            // Right Side - Role Details & Permissions
            Expanded(child: _buildRoleDetailForm()),
          ],
        ),
      ),
    );
  }

  Widget _buildRolesList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              'Roles',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: const Color(0xFF1E293B),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 36,
              child: TextField(
                controller: _searchCtrl,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: 'Search role...',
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
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: _roles.length,
              itemBuilder: (context, index) {
                final role = _roles[index];
                final isSelected = _selectedRoleIndex == index;
                return InkWell(
                  onTap: () => _loadRole(index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF1F5F9)
                          : Colors.transparent,
                      border: Border(
                        left: BorderSide(
                          color: isSelected
                              ? const Color(0xFF2F6FED)
                              : Colors.transparent,
                          width: 4,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: role['color'].withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            role['icon'],
                            color: role['color'],
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                role['name'],
                                style: GoogleFonts.montserrat(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                '${role['users']} ${role['users'] == 1 ? 'User' : 'Users'}',
                                style: GoogleFonts.manrope(
                                  color: const Color(0xFF64748B),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.more_vert,
                            color: Color(0xFF94A3B8),
                            size: 20,
                          ),
                          onSelected: (value) {
                            if (value == 'change_icon') {
                              _showIconPickerDialog(index);
                            } else if (value == 'view_users') {
                              _showViewUsersDialog(index);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'view_users',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.group_outlined,
                                    size: 18,
                                    color: Colors.grey.shade700,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'View Users',
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'change_icon',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.palette_outlined,
                                    size: 18,
                                    color: Colors.grey.shade700,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Change Icon & Color',
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Pagination Placeholder
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _pageArrow(Icons.chevron_left, enabled: false),
                const SizedBox(width: 8),
                _pageArrow(Icons.keyboard_arrow_left, enabled: false),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '1',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: const Color(0xFF2F6FED),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'of 1',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(width: 8),
                _pageArrow(Icons.keyboard_arrow_right, enabled: false),
                const SizedBox(width: 8),
                _pageArrow(Icons.chevron_right, enabled: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showViewUsersDialog(int roleIndex) {
    final roleName = _roles[roleIndex]['name'];
    // Mock user data for the specific role
    final List<Map<String, String>> users = [
      {'name': 'Hasan Ali', 'username': '@hasan_ali', 'status': 'Active'},
      {'name': 'Kabir Hasan', 'username': '@kabir_h', 'status': 'Active'},
      {'name': 'Tasnim Ahmed', 'username': '@tasnim_a', 'status': 'Inactive'},
    ].take(_roles[roleIndex]['users']).toList();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Users with Role',
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              roleName,
              style: GoogleFonts.montserrat(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 450,
          child: users.isEmpty
              ? Container(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.group_off_outlined,
                        size: 48,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No users assigned to this role yet.',
                        style: GoogleFonts.manrope(
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Divider(height: 1),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 400),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: users.length,
                        separatorBuilder: (_, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: const Color(0xFFF1F5F9),
                                  child: Text(
                                    user['name']![0],
                                    style: GoogleFonts.montserrat(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: const Color(0xFF2F6FED),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user['name']!,
                                        style: GoogleFonts.manrope(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        user['username']!,
                                        style: GoogleFonts.manrope(
                                          fontSize: 13,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: user['status'] == 'Active'
                                        ? Colors.green.withValues(alpha: 0.1)
                                        : Colors.red.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    user['status']!,
                                    style: GoogleFonts.manrope(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: user['status'] == 'Active'
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Close',
              style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2F6FED),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushNamed(AppRoutes.users);
            },
            child: Text(
              'Manage Users',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showIconPickerDialog(int roleIndex) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Customize Role Appearance',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Icon',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _availableIcons.map((icon) {
                  final isSelected = _roles[roleIndex]['icon'] == icon;
                  return InkWell(
                    onTap: () {
                      setState(() => _roles[roleIndex]['icon'] = icon);
                      Navigator.pop(ctx);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _roles[roleIndex]['color'].withValues(alpha: 0.15)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? _roles[roleIndex]['color']
                              : Colors.grey.shade200,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        icon,
                        color: isSelected
                            ? _roles[roleIndex]['color']
                            : Colors.grey.shade600,
                        size: 24,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'Select Color',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _availableColors.map((color) {
                  final isSelected = _roles[roleIndex]['color'] == color;
                  return InkWell(
                    onTap: () {
                      setState(() => _roles[roleIndex]['color'] = color);
                      Navigator.pop(ctx);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.black87 : Colors.white,
                          width: 2.5,
                        ),
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: color.withValues(alpha: 0.4),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Close',
              style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pageArrow(IconData icon, {bool enabled = true}) {
    return Icon(
      icon,
      size: 20,
      color: enabled ? const Color(0xFF64748B) : const Color(0xFFCBD5E1),
    );
  }

  Widget _buildRoleDetailForm() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Role Details Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Role Details',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildInputField('Role Name', _roleNameCtrl),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 3,
                      child: _buildInputField('Description', _descriptionCtrl),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          // Permissions Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Row(
              children: [
                Text(
                  'Permissions',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: _selectAll,
                      onChanged: _toggleSelectAll,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      activeColor: const Color(0xFF2F6FED),
                    ),
                    Text(
                      'Select All',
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildPermissionsGrid(),
            ),
          ),
          // Footer Actions
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE85B61),
                    side: const BorderSide(color: Color(0xFFFEE2E2)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {},
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: Text(
                    'Delete Role',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                  ),
                ),
                const Spacer(),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {},
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6FED),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {},
                  icon: const Icon(Icons.save_outlined, size: 20),
                  label: Text(
                    'Save Role',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(
                  width: 60,
                ), // Added space to avoid messenger icon
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller, {
    FocusNode? focusNode,
    VoidCallback? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          focusNode: focusNode,
          onSubmitted: (_) => onSubmitted?.call(),
          textInputAction: onSubmitted != null
              ? (label == 'Description'
                    ? TextInputAction.done
                    : TextInputAction.next)
              : null,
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
              vertical: 10,
            ),
          ),
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: const Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionsGrid() {
    final groups = _permissionGroups.keys.toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine number of columns based on width
        int columnCount = 3;
        if (constraints.maxWidth < 600) {
          columnCount = 1;
        } else if (constraints.maxWidth < 900) {
          columnCount = 2;
        }

        // Distribute groups into columns for masonry-style layout (no vertical gaps)
        List<List<String>> columns = List.generate(columnCount, (_) => []);
        for (int i = 0; i < groups.length; i++) {
          columns[i % columnCount].add(groups[i]);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(columnCount, (columnIndex) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: columnIndex < columnCount - 1 ? 24.0 : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: columns[columnIndex].map((groupName) {
                    final perms = _permissionGroups[groupName]!;
                    IconData groupIcon = _getGroupIcon(groupName);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 32.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                groupIcon,
                                size: 20,
                                color: const Color(0xFF1E293B),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  groupName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.montserrat(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...perms.map((perm) {
                            final isSelected = _selectedPerms.contains(
                              perm['slug'],
                            );
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: InkWell(
                                onTap: () => _togglePerm(perm['slug']),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: isSelected,
                                        onChanged: (_) =>
                                            _togglePerm(perm['slug']),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        activeColor: const Color(0xFF2F6FED),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        perm['name'],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.manrope(
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          fontSize: 14,
                                          color: isSelected
                                              ? const Color(0xFF1E293B)
                                              : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  IconData _getGroupIcon(String groupName) {
    if (groupName.contains('Dashboard')) return Icons.dashboard_outlined;
    if (groupName.contains('Patient')) return Icons.person_outline;
    if (groupName.contains('Appointment')) return Icons.calendar_today_outlined;
    if (groupName.contains('Doctor')) return Icons.medical_services_outlined;
    if (groupName.contains('Billing')) {
      return Icons.account_balance_wallet_outlined;
    }
    if (groupName.contains('Reports')) return Icons.bar_chart_outlined;
    if (groupName.contains('Pharmacy')) return Icons.medication_outlined;
    if (groupName.contains('User')) return Icons.people_outline;
    if (groupName.contains('Settings')) return Icons.settings_outlined;
    return Icons.folder_open;
  }
}

class _AddRoleDialog extends StatefulWidget {
  final Function(String name, String desc) onRoleCreated;
  final Widget Function(
    String label,
    TextEditingController controller, {
    FocusNode? focusNode,
    VoidCallback? onSubmitted,
  })
  buildInputField;

  const _AddRoleDialog({
    required this.onRoleCreated,
    required this.buildInputField,
  });

  @override
  State<_AddRoleDialog> createState() => _AddRoleDialogState();
}

class _AddRoleDialogState extends State<_AddRoleDialog> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _nameNode = FocusNode();
  final _descNode = FocusNode();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _nameNode.dispose();
    _descNode.dispose();
    super.dispose();
  }

  void _handleCreate() {
    if (_nameCtrl.text.trim().isEmpty) return;
    widget.onRoleCreated(_nameCtrl.text.trim(), _descCtrl.text.trim());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      title: Text(
        'Add New Role',
        style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.buildInputField(
              'Role Name',
              _nameCtrl,
              focusNode: _nameNode,
              onSubmitted: () => _descNode.requestFocus(),
            ),
            const SizedBox(height: 16),
            widget.buildInputField(
              'Description',
              _descCtrl,
              focusNode: _descNode,
              onSubmitted: _handleCreate,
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
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: _handleCreate,
          child: Text(
            'Create Role',
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
