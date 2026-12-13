import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';

class PatientTopNav extends StatelessWidget implements PreferredSizeWidget {
  const PatientTopNav({super.key, required this.active});

  /// active should be a route name from AppRoutes.
  final String active;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  void _showShortcuts(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keyboard Shortcuts'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Date fields'),
            SizedBox(height: 4),
            Text('• Up / Down: change day (month/year after Left/Right)'),
            Text('• Left / Right: move Day → Month → Year'),
            Text('• Space: open/close calendar'),
            Text('• Enter: confirm / next field'),
            SizedBox(height: 10),
            Text('Search'),
            SizedBox(height: 4),
            Text('• Enter: open patient search dialog'),
            Text('• Up / Down: move selection'),
            Text('• Enter: select row    • Esc: close'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Edit Invoice & Reg',
        AppRoutes.editInvoice,
        Icons.receipt_long_outlined,
      ),
      ('New Patient', AppRoutes.newPatient, Icons.person_add_alt_1),
      ('Patient List', AppRoutes.patients, Icons.people_alt_outlined),
    ];

    const primary = Color(0xFF0F6DDC);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFF),
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Colors.white,
              foregroundColor: primary,
              side: BorderSide(color: primary, width: 1.2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard),
            icon: const Icon(Icons.arrow_back_ios_new, size: 16),
            label: Text(
              'Back',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in items)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            backgroundColor: active == item.$2
                                ? primary
                                : Colors.white,
                            foregroundColor: active == item.$2
                                ? Colors.white
                                : primary,
                            side: BorderSide(color: primary, width: 1.2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            if (active == item.$2 ||
                                ModalRoute.of(context)?.settings.name ==
                                    item.$2) {
                              return;
                            }
                            Navigator.of(context).pushReplacementNamed(item.$2);
                          },
                          icon: Icon(item.$3, size: 18),
                          label: Text(
                            item.$1,
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Colors.white,
              foregroundColor: primary,
              side: BorderSide(color: primary, width: 1.2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _showShortcuts(context),
            icon: const Icon(Icons.info_outline, size: 18),
            label: Text(
              'Info',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


