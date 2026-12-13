import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';

class UsersTopNav extends StatelessWidget implements PreferredSizeWidget {
  const UsersTopNav({super.key, required this.active, this.onAddUser});

  final String active;
  final VoidCallback? onAddUser;

  static const _primary = Color(0xFF0F6DDC);
  static const _height = 60.0;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Add User', Icons.person_add_alt_1, AppRoutes.users),
      ('User List', Icons.people_outlined, AppRoutes.users),
('User Role', Icons.admin_panel_settings, AppRoutes.userRoles),
    ];

    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFF),
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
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
for (int i = 0; i < items.length; i++) ...[
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          backgroundColor: active == items[i].$3 ? _primary : Colors.white,
                          foregroundColor: active == items[i].$3 ? Colors.white : _primary,
                          side: const BorderSide(color: _primary, width: 1.2),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: i == 0 
                          ? onAddUser 
                          : () => Navigator.of(context).pushReplacementNamed(items[i].$3),
                        icon: Icon(items[i].$2, size: 18),
                        label: Text(
                          items[i].$1,
                          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                      if (i != items.length - 1) const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: Colors.white,
                  foregroundColor: _primary,
                  side: const BorderSide(color: _primary, width: 1.2),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Row(
                        children: const [
                          Icon(Icons.keyboard_alt_outlined, color: _primary),
                          SizedBox(width: 8),
                          Text('Keyboard Shortcuts'),
                        ],
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Enter  : Next field / select', style: TextStyle(fontWeight: FontWeight.w700)),
                          SizedBox(height: 4),
                          Text('Shift+Enter : Previous field', style: TextStyle(fontWeight: FontWeight.w700)),
                          SizedBox(height: 4),
                          Text('Space : Open dialog', style: TextStyle(fontWeight: FontWeight.w700)),
                          SizedBox(height: 4),
                          Text('Arrow Up/Down : Navigate list', style: TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.info_outline, size: 18),
                label: Text(
                  'info',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
