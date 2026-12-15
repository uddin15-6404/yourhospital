import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';

class HospitalTopNav extends StatelessWidget implements PreferredSizeWidget {
  const HospitalTopNav({super.key, required this.active});

  final String active;

  static const _primary = Color(0xFF0F6DDC);
  static const _height = 60.0;

  static const _items = [
    ('Admission', Icons.person_add_alt_1_outlined, AppRoutes.hospitalAdmission),
    ('Bed Change', Icons.swap_horiz, AppRoutes.hospitalBedChange),
    ('Advance', Icons.payments_outlined, AppRoutes.hospitalAdvanceCollection),
    (
      'Procedure',
      Icons.medical_services_outlined,
      AppRoutes.hospitalProcedureEntry,
    ),
    ('Release', Icons.logout, AppRoutes.hospitalReleases),
    (
      'Due Collection',
      Icons.account_balance_wallet_outlined,
      AppRoutes.hospitalDueCollection,
    ),
    ('Bed Info', Icons.bed_outlined, AppRoutes.hospitalBedInfo),
  ];

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  Widget _button({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        backgroundColor: selected ? _primary : Colors.white,
        foregroundColor: selected ? Colors.white : _primary,
        side: const BorderSide(color: _primary, width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: GoogleFonts.montserrat(
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFF),
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          _button(
            label: 'Back',
            icon: Icons.arrow_back_ios_new,
            selected: false,
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (label, icon, route) in _items) ...[
                      _button(
                        label: label,
                        icon: icon,
                        selected: active == route,
                        onPressed: () {
                          if (active == route) return;
                          Navigator.of(context).pushReplacementNamed(route);
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
