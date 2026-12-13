import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';
import 'users_top_nav.dart';
import '../../models/user.dart';
import '../../services/user_api.dart';

class UserRolesScreen extends StatefulWidget {
  const UserRolesScreen({super.key});

  @override
  State<UserRolesScreen> createState() => _UserRolesScreenState();
}

class _UserRolesScreenState extends State<UserRolesScreen> {
  int _selectedIndex = 0;
  List<Role> _roles = [];
  List<Permission> _allPermissions = [];
  bool _isLoading = true;
  final _api = UserApi();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _api.getRoles(),
        _api.getPermissions(),
      ]);
      setState(() {
        _roles = results[0] as List<Role>;
        _allPermissions = results[1] as List<Permission>;
        _isLoading = false;
        if (_selectedIndex >= _roles.length) {
          _selectedIndex = 0;
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _fetchRoles() async {
    // Keep for backward compatibility or refresh
    await _fetchData();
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
bottom: UsersTopNav(active: AppRoutes.userRoles),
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
                                else if (_roles.isEmpty)
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(40),
                                      child: Text(
                                        'No roles found',
                                        style: GoogleFonts.manrope(color: Colors.grey),
                                      ),
                                    ),
                                  )
                                else
                                  _buildRolesList(),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        children: [
                          _actionButton(
                            label: 'Add Role',
                            icon: Icons.add_circle,
                            color: const Color(0xFF59A174),
                            onPressed: _showCreateRoleDialog,
                          ),
                          const SizedBox(height: 12),
                          _actionButton(
                            label: 'Edit Role',
                            icon: Icons.edit,
                            color: const Color(0xFF2F6FED),
                            onPressed: _roles.isEmpty ? null : () => _editRole(_roles[_selectedIndex]),
                          ),
                          const SizedBox(height: 12),
                          _actionButton(
                            label: 'View Permissions',
                            icon: Icons.verified_user,
                            color: const Color(0xFFE3A500),
                            onPressed: _roles.isEmpty ? null : () => _viewPermissions(_roles[_selectedIndex]),
                          ),
                          const SizedBox(height: 12),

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
            child: const Icon(Icons.admin_panel_settings, color: Color(0xFF0F6DDC)),
          ),
          const SizedBox(width: 10),
          Text(
            'User Roles',
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F6DDC),
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRolesList() {
    return SizedBox(
      width: double.infinity,
      child: DataTable(
        headingRowHeight: 44,
        dataRowMinHeight: 40,
        columns: const [
          DataColumn(label: Text('Role Name')),
          DataColumn(label: Text('Slug')),
          DataColumn(label: Text('Permissions')),
        ],
        rows: List.generate(_roles.length, (index) {
          final role = _roles[index];
          return DataRow(
            selected: _selectedIndex == index,
            onSelectChanged: (_) => setState(() => _selectedIndex = index),
            cells: [
              DataCell(Text(role.name, style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
              DataCell(Text(role.slug, style: GoogleFonts.manrope())),
              DataCell(Text(role.permissions.length.toString(), style: GoogleFonts.manrope(fontWeight: FontWeight.w700))),
            ],
          );
        }),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w700, color: Colors.grey)),
          ),
          Expanded(child: Text(value, style: GoogleFonts.manrope(fontWeight: FontWeight.w800))),
        ],
      ),
    );
  }

  void _viewPermissions(Role role) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${role.name} Permissions', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Role', role.name),
              _detailRow('Slug', role.slug),
              const SizedBox(height: 16),
              Text('Permission Slugs:', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (role.permissions.isEmpty)
                Text('No permissions assigned', style: GoogleFonts.manrope(fontStyle: FontStyle.italic, color: Colors.grey))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: role.permissions.map((p) => 
                    Chip(
                      label: Text(p, style: const TextStyle(fontSize: 12)), 
                      backgroundColor: Colors.blue.shade50,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    )
                  ).toList(),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  void _editRole(Role role) {
    final nameCtrl = TextEditingController(text: role.name);
    final slugCtrl = TextEditingController(text: role.slug);
    List<int> selectedPerms = List.from(role.permissionIDs);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit Role', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: _inputDecoration('Role Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: slugCtrl,
                    decoration: _inputDecoration('Slug'),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Permissions:', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _allPermissions.length,
                      itemBuilder: (context, index) {
                        final perm = _allPermissions[index];
                        final isSelected = selectedPerms.contains(perm.id);
                        return CheckboxListTile(
                          title: Text(perm.name, style: const TextStyle(fontSize: 14)),
                          subtitle: Text(perm.slug, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          value: isSelected,
                          onChanged: (v) {
                            setDialogState(() {
                              if (v == true) {
                                selectedPerms.add(perm.id);
                              } else {
                                selectedPerms.remove(perm.id);
                              }
                            });
                          },
                          dense: true,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || slugCtrl.text.isEmpty) return;
                
                final updatedRole = Role(
                  id: role.id,
                  name: nameCtrl.text,
                  slug: slugCtrl.text,
                  permissionIDs: selectedPerms,
                );

                try {
                  await _api.saveRole(updatedRole);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _fetchRoles();
                  if (mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('Role "${nameCtrl.text}" updated')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateRoleDialog() {
    final nameCtrl = TextEditingController();
    final slugCtrl = TextEditingController();
    List<int> selectedPerms = [];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Create New Role', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: _inputDecoration('Role Name *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: slugCtrl,
                    decoration: _inputDecoration('Slug *'),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Permissions:', style: GoogleFonts.manrope(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _allPermissions.length,
                      itemBuilder: (context, index) {
                        final perm = _allPermissions[index];
                        final isSelected = selectedPerms.contains(perm.id);
                        return CheckboxListTile(
                          title: Text(perm.name, style: const TextStyle(fontSize: 14)),
                          subtitle: Text(perm.slug, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          value: isSelected,
                          onChanged: (v) {
                            setDialogState(() {
                              if (v == true) {
                                selectedPerms.add(perm.id);
                              } else {
                                selectedPerms.remove(perm.id);
                              }
                            });
                          },
                          dense: true,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || slugCtrl.text.isEmpty) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill name and slug')),
                    );
                  }
                  return;
                }

                final newRole = Role(
                  id: 0,
                  name: nameCtrl.text,
                  slug: slugCtrl.text,
                  permissionIDs: selectedPerms,
                );

                try {
                  await _api.saveRole(newRole);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _fetchRoles();
                  if (mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('Role "${nameCtrl.text}" created')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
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
      labelStyle: TextStyle(color: Colors.blue.shade600, fontSize: 12, fontWeight: FontWeight.w700),
      isDense: true,
      visualDensity: const VisualDensity(horizontal: -0.5, vertical: -0.5),
      filled: true,
      fillColor: const Color(0xFFF1F4F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: const Color(0xFF9BB9E4).withValues(alpha: 0.9), width: 1.1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: const Color(0xFF9BB9E4).withValues(alpha: 0.9), width: 1.1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2F6FED), width: 1.3),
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
    final bg = dimmed || onPressed == null ? color.withValues(alpha: 0.35) : color;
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
      label: Text(label, style: GoogleFonts.manrope(fontWeight: FontWeight.w800)),
    );
  }
}
