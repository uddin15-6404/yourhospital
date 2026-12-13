import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';
import 'users_top_nav.dart';
import '../../models/user.dart';
import '../../services/user_api.dart';
import '../../services/auth_utils.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  int _selectedIndex = 0;
  List<User> _users = [];
  List<Role> _roles = [];
  bool _isLoading = true;
  final _api = UserApi();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([_api.getUsers(), _api.getRoles()]);
      if (!mounted) return;
      setState(() {
        _users = results[0] as List<User>;
        _roles = results[1] as List<Role>;
        _isLoading = false;
        if (_selectedIndex >= _users.length) {
          _selectedIndex = 0;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _fetchUsers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final users = await _api.getUsers();
      if (!mounted) return;
      setState(() {
        _users = users;
        _isLoading = false;
        if (_selectedIndex >= _users.length) {
          _selectedIndex = 0;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: UsersTopNav(
          active: AppRoutes.users,
          onAddUser: _showCreateUserDialog,
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1024),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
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
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeader(),
                                const SizedBox(height: 16),
                                if (_isLoading)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(40),
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                else if (_users.isEmpty)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(40),
                                      child: Text(
                                        'No users found',
                                        style: GoogleFonts.manrope(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  _buildUserList(),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        children: [
                          _actionButton(
                            label: 'Add User',
                            icon: Icons.person_add_alt_1,
                            color: const Color(0xFF59A174),
                            onPressed: _showCreateUserDialog,
                          ),
                          const SizedBox(height: 12),
                          _actionButton(
                            label: 'Edit User',
                            icon: Icons.edit,
                            color: const Color(0xFF2F6FED),
                            dimmed: _users.isEmpty,
                            onPressed: _users.isNotEmpty
                                ? () => _editUser(_users[_selectedIndex])
                                : null,
                          ),
                          const SizedBox(height: 12),
                          _actionButton(
                            label: 'View User',
                            icon: Icons.visibility,
                            color: const Color(0xFFE3A500),
                            dimmed: _users.isEmpty,
                            onPressed: _users.isNotEmpty
                                ? () => _viewUser(_users[_selectedIndex])
                                : null,
                          ),
                          const SizedBox(height: 12),
                          _actionButton(
                            label: 'Delete User',
                            icon: Icons.delete,
                            color: const Color(0xFFE85B61),
                            dimmed: _users.isEmpty,
                            onPressed: _users.isNotEmpty
                                ? () => _deleteUser(_users[_selectedIndex])
                                : null,
                          ),
                        ],
                      ),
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

  Widget _buildHeader() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.lightBlue.shade50,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.manage_accounts, color: Color(0xFF0F6DDC)),
          ),
          const SizedBox(width: 10),
          Text(
            'User List',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F6DDC),
              fontSize: 18,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '(${_users.length})',
            style: GoogleFonts.manrope(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    return SizedBox(
      width: double.infinity,
      child: DataTable(
        headingRowHeight: 44,
        dataRowMinHeight: 40,
        columns: const [
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Username')),
          DataColumn(label: Text('Roles')),
          DataColumn(label: Text('Status')),
        ],
        rows: List.generate(_users.length, (index) {
          final user = _users[index];
          return DataRow(
            selected: _selectedIndex == index,
            onSelectChanged: (_) => setState(() => _selectedIndex = index),
            cells: [
              DataCell(
                Text(
                  user.name,
                  style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
                ),
              ),
              DataCell(Text(user.username)),
              DataCell(Text(user.roles.join(', '))),
              DataCell(_statusChip(user.status)),
            ],
          );
        }),
      ),
    );
  }

  Widget _statusChip(String status) {
    final color = status.toLowerCase() == 'active'
        ? Colors.green
        : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.manrope(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    bool dimmed = false,
    VoidCallback? onPressed,
  }) {
    final bg = dimmed || onPressed == null
        ? color.withValues(alpha: 0.35)
        : color;
    final fg = dimmed ? Colors.grey.shade700 : Colors.white;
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

  void _viewUser(User user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'User Details',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _detailRow('Name', user.name),
            _detailRow('Username', user.username),
            _detailRow('Roles', user.roles.join(', ')),
            _detailRow('Status', user.status),
            _detailRow('Joined', user.createdAt ?? 'N/A'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _editUser(user);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w700,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  void _editUser(User user) {
    final nameCtrl = TextEditingController(text: user.name);
    final usernameCtrl = TextEditingController(text: user.username);
    final passwordCtrl = TextEditingController();
    int roleID = user.roleIDs.isNotEmpty ? user.roleIDs.first : 2;
    String status = user.status;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Edit User',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: _inputDecoration('Full Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: usernameCtrl,
                  decoration: _inputDecoration('Username'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: _inputDecoration(
                    'New Password (leave blank to keep)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _roles.any((r) => r.id == roleID)
                      ? roleID
                      : (_roles.isNotEmpty ? _roles.first.id : null),
                  items: _roles
                      .map(
                        (r) =>
                            DropdownMenuItem(value: r.id, child: Text(r.name)),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => roleID = v ?? roleID),
                  decoration: _inputDecoration('Role'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  items: const ['active', 'inactive']
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setDialogState(() => status = v ?? 'active'),
                  decoration: _inputDecoration('Status'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || usernameCtrl.text.isEmpty) return;

                final updatedUser = User(
                  id: user.id,
                  name: nameCtrl.text,
                  username: usernameCtrl.text,
                  password: passwordCtrl.text,
                  status: status,
                  roles: [], // Backend handles this
                  roleIDs: [roleID],
                );

                try {
                  await _api.saveUser(updatedUser);
                  if (ctx.mounted) Navigator.pop(ctx);

                  // Check if current user changed their own password
                  final currentUserId = await AuthUtils.getUserId();
                  if (!mounted) return;
                  if (updatedUser.id == currentUserId &&
                      passwordCtrl.text.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Your password was updated. Logging out...',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                    await Future.delayed(const Duration(seconds: 2));
                    if (!mounted) return;
                    await AuthUtils.logout();
                    if (!mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.login,
                      (route) => false,
                    );
                    return;
                  }

                  await _fetchUsers();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('User "${nameCtrl.text}" updated'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateUserDialog() {
    final nameCtrl = TextEditingController();
    final usernameCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    int? roleID = _roles.isNotEmpty ? _roles.first.id : null;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Create New User',
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: _inputDecoration('Full Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: usernameCtrl,
                  decoration: _inputDecoration('Username *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: _inputDecoration('Password *'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: roleID,
                  items: _roles
                      .map(
                        (r) =>
                            DropdownMenuItem(value: r.id, child: Text(r.name)),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => roleID = v),
                  decoration: _inputDecoration('Role *'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty ||
                    usernameCtrl.text.isEmpty ||
                    passwordCtrl.text.isEmpty ||
                    roleID == null) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please fill all required fields'),
                      ),
                    );
                  }
                  return;
                }

                final newUser = User(
                  id: 0,
                  name: nameCtrl.text,
                  username: usernameCtrl.text,
                  password: passwordCtrl.text,
                  status: 'active',
                  roles: [],
                  roleIDs: [roleID!],
                );

                try {
                  await _api.saveUser(newUser);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (!mounted) return;
                  await _fetchUsers();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('User "${nameCtrl.text}" created'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2F6FED), width: 1.3),
      ),
    );
  }

  void _deleteUser(User user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Delete User',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to delete "${user.name}"?',
          style: GoogleFonts.manrope(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE85B61),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'User "${user.name}" delete not implemented yet',
                  ),
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
