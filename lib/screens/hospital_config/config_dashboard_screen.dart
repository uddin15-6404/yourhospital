import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';

class ConfigDashboardScreen extends StatelessWidget {
  const ConfigDashboardScreen({super.key});

  static const _items = <({IconData icon, String title, String route})>[
    (
      icon: Icons.security_outlined,
      title: 'Roles & Permissions',
      route: AppRoutes.configRole,
    ),
    (
      icon: Icons.apartment_outlined,
      title: 'Department Settings',
      route: AppRoutes.configDepartment,
    ),
    (
      icon: Icons.tag_outlined,
      title: 'Prefix Settings',
      route: AppRoutes.configPrefix,
    ),
    (
      icon: Icons.receipt_long_outlined,
      title: 'Invoice Template',
      route: AppRoutes.configInvoiceTemplate,
    ),
    (
      icon: Icons.category_outlined,
      title: 'Category Settings',
      route: AppRoutes.configCategory,
    ),
    (
      icon: Icons.medical_services_outlined,
      title: 'Collection Kit',
      route: AppRoutes.configCollectionKit,
    ),
    (
      icon: Icons.biotech_outlined,
      title: 'Lab Test Settings',
      route: AppRoutes.configLabTest,
    ),
    (
      icon: Icons.local_hospital_outlined,
      title: 'OPD Service Settings',
      route: AppRoutes.configOpdService,
    ),
    (
      icon: Icons.medical_services_outlined,
      title: 'Hospital Services',
      route: AppRoutes.configHospitalServices,
    ),
    (
      icon: Icons.inventory_2_outlined,
      title: 'Inventory Items',
      route: AppRoutes.configInventoryItems,
    ),
    (
      icon: Icons.bed_outlined,
      title: 'Hospital Beds',
      route: AppRoutes.configHospitalBeds,
    ),
    (
      icon: Icons.local_pharmacy_outlined,
      title: 'Pharmacy Suppliers',
      route: AppRoutes.configPharmacySuppliers,
    ),
    (
      icon: Icons.medical_information_outlined,
      title: 'Pharmacy Medicine Groups',
      route: AppRoutes.configPharmacyMedicineGroups,
    ),
    (
      icon: Icons.medication_outlined,
      title: 'Pharmacy Medicines',
      route: AppRoutes.configPharmacyMedicines,
    ),

    (
      icon: Icons.account_balance_outlined,
      title: 'Head of Account',
      route: AppRoutes.configHeadOfAccount,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 128,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.2),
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
        ),
      ),
      backgroundColor: AppColors.light,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'Admin Config Dashboard',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Choose a Config module to configure system settings.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _items
                    .map((item) => _ConfigTile(item: item))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfigTile extends StatelessWidget {
  const _ConfigTile({required this.item});

  final ({IconData icon, String title, String route}) item;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(context).pushReplacementNamed(item.route),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.title,
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
