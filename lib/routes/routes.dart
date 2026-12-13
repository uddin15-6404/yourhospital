import 'package:flutter/material.dart';

import '../screens/setup/setup_hospital_uuid_screen.dart';
import '../screens/setup/welcome_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/patients/patients_screen.dart';
import '../screens/patients/edit_invoice_screen.dart';
import '../screens/patients/new_patient_screen.dart';
import '../screens/consultation/consultation_invoice_screen.dart';
import '../screens/consultation/consultation_due_collection_screen.dart';
import '../screens/consultation/consultation_reprint_screen.dart';
import '../screens/diagnostics/diagnostics_invoice_screen.dart';
import '../screens/diagnostics/diagnostics_due_collection_screen.dart';
import '../screens/diagnostics/diagnostics_reprint_screen.dart';
import '../screens/diagnostics/diagnostics_invoice_return_screen.dart';
import '../screens/opd/opd_invoice_screen.dart';
import '../screens/opd/opd_due_collection_screen.dart';
import '../screens/opd/opd_reprint_screen.dart';
import '../screens/investigation/investigation_reporting_screen.dart';
import '../screens/inventory/inventory_screen.dart';
import '../screens/inventory/inventory_stock_in_screen.dart';
import '../screens/inventory/inventory_stock_out_screen.dart';
import '../screens/inventory/inventory_stock_adjustment_screen.dart';
import '../screens/inventory/inventory_stock_expiry_screen.dart';
import '../screens/inventory/inventory_stock_damage_screen.dart';
import '../screens/inventory/inventory_stock_list_screen.dart';
import '../screens/pharmacy/pharmacy_screen.dart';
import '../screens/pharmacy/pharmacy_sales_screen.dart';
import '../screens/pharmacy/pharmacy_due_collection_screen.dart';
import '../screens/pharmacy/pharmacy_stock_in_screen.dart';
import '../screens/pharmacy/pharmacy_medicine_return_screen.dart';
import '../screens/users/users_screen.dart';
import '../screens/users/doctor/doctor_users_screen.dart';
import '../screens/users/lab_incharge/lab_incharge_screen.dart';
import '../screens/users/lab_incharge/lab_incharge_users_screen.dart';
import '../screens/users/pc_screen.dart';
import '../screens/users/user_roles_screen.dart';
import '../screens/accounts/voucher_posting_screen.dart';
import '../screens/hospital_config/config_dashboard_screen.dart';
import '../screens/hospital_config/config_prefix_screen.dart';
import '../screens/hospital_config/config_role_screen.dart';
import '../screens/hospital_config/config_display_screen.dart';
import '../screens/hospital_config/config_report_template_screen.dart';
import '../screens/hospital_config/config_department_screen.dart';
import '../screens/hospital_config/config_collection_kit_screen.dart';
import '../screens/hospital_config/config_category_screen.dart';
import '../screens/hospital_config/config_lab_test_screen.dart';
import '../screens/hospital_config/config_opd_service_screen.dart';
import '../screens/hospital_config/config_head_of_account_screen.dart';
import '../screens/hospital_config/config_inventory_items_screen.dart';
import '../screens/hospital_config/config_pharmacy_suppliers_screen.dart';
import '../screens/hospital_config/config_pharmacy_medicine_groups_screen.dart';
import '../screens/hospital_config/config_pharmacy_medicines_screen.dart';
import '../screens/hospital_config/config_hospital_beds_screen.dart';
import '../screens/hospital_config/config_hospital_services_screen.dart';
import '../screens/hospital_config/config_invoice_template_screen.dart';
import '../screens/profile/user_profile_screen.dart';
import '../screens/renew/renew_screen.dart';
import '../screens/laboratory/laboratory_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/hospital/hospital_admission_screen.dart';
import '../screens/hospital/hospital_bed_change_screen.dart';
import '../screens/hospital/hospital_advance_collection_screen.dart';
import '../screens/hospital/hospital_procedure_entry_screen.dart';
import '../screens/hospital/hospital_due_collection_screen.dart';
import '../screens/hospital/hospital_releases_screen.dart';
import '../screens/hospital/hospital_bed_info_screen.dart';
import '../hospital_view/view_all_hospitals.dart';

class AppRoutes {
  static const String welcome = '/welcome';
  static const String config = '/config';
  static const String setupHospitalUuid = '/config-hospital-uuid';
  static const String login = '/';
  static const String dashboard = '/dashboard';
  static const String adminDashboard = '/admin-dashboard';
  static const String patients = '/patients';
  static const String editInvoice = '/edit-invoice';
  static const String newPatient = '/new-patient';
  static const String viewAllHospitals = '/view-all-hospitals';
  static const String consultation = '/consultation';
  static const String consultationDue = '/consultation-due';
  static const String consultationReprint = '/consultation-reprint';
  static const String diagnostics = '/diagnostics';
  static const String diagnosticsReturn = '/diagnostics-return';
  static const String diagnosticsDue = '/diagnostics-due';
  static const String diagnosticsReprint = '/diagnostics-reprint';
  static const String opd = '/opd';
  static const String opdDue = '/opd-due';
  static const String opdReprint = '/opd-reprint';
  static const String investigation = '/investigation-reporting';
  static const String inventory = '/inventory';
  static const String inventoryStockIn = '/inventory/stock-in';
  static const String inventoryStockOut = '/inventory/stock-out';
  static const String inventoryStockAdjustment = '/inventory/stock-adjustment';
  static const String inventoryStockExpiry = '/inventory/stock-expiry';
  static const String inventoryStockDamage = '/inventory/stock-damage';
  static const String inventoryStockList = '/inventory/stock-list';
  static const String pharmacy = '/pharmacy';
  static const String pharmacySales = '/pharmacy/sales';
  static const String pharmacyDue = '/pharmacy/due-collection';
  static const String pharmacyStockIn = '/pharmacy/stock-in';
  static const String pharmacyReturn = '/pharmacy/medicine-return';
  static const String users = '/users';
  static const String doctorUsers = '/users/doctors';
  static const String labIncharge = '/users/lab-incharge';
  static const String labInchargeUsers = '/users/lab-incharge-users';
  static const String pcUsers = '/users/pc';
  static const String adminUsers = '/users/admin';
  static const String userRoles = '/users/roles';
  static const String accountsVoucherPosting = '/accounts/voucher-posting';
  static const String configPrefix = '/config/prefix';
  static const String configInvoiceTemplate = '/config/invoice-template';
  static const String configRole = '/config/role';
  static const String configDisplay = '/config/display';
  static const String configReportTemplate = '/config/report-template-settings';
  static const String configDepartment = '/config/department';
  static const String configCollectionKit = '/config/collection-kit';
  static const String configCategory = '/config/category';
  static const String configLabTest = '/config/lab-test';
  static const String configOpdService = '/config/opd-service';
  static const String configHeadOfAccount = '/config/head-of-account';
  static const String configInventoryItems = '/config/inventory-items';
  static const String configPharmacySuppliers = '/config/pharmacy-suppliers';
  static const String configPharmacyMedicineGroups =
      '/config/pharmacy-medicine-groups';
  static const String configPharmacyMedicines = '/config/pharmacy-medicines';
  static const String configHospitalBeds = '/config/hospital-beds';
  static const String configHospitalServices = '/config/hospital-services';
  static const String userProfile = '/user-profile';
  static const String renew = '/renew';
  static const String laboratory = '/laboratory';
  static const String reports = '/reports';
  static const String hospitalAdmission = '/hospital-admission';
  static const String hospitalBedChange = '/hospital-bed-change';
  static const String hospitalAdvanceCollection =
      '/hospital-advance-collection';
  static const String hospitalProcedureEntry = '/hospital-procedure-entry';
  static const String hospitalReleases = '/hospital-releases';
  static const String hospitalDueCollection = '/hospital-due-collection';
  static const String hospitalBedInfo = '/hospital-bed-info';

  static Map<String, WidgetBuilder> get routes => {
    welcome: (_) => const WelcomeScreen(),
    config: (_) => const ConfigDashboardScreen(),
    setupHospitalUuid: (_) => const SetupHospitalUuidScreen(),
    login: (_) => const LoginScreen(),
    dashboard: (_) => const DashboardScreen(),
    adminDashboard: (_) => const DashboardScreen(),
    patients: (_) => const PatientsScreen(),
    editInvoice: (_) => const EditInvoiceScreen(),
    newPatient: (_) => const NewPatientScreen(),
    consultation: (_) => const ConsultationInvoiceScreen(),
    consultationDue: (_) => const ConsultationDueCollectionScreen(),
    viewAllHospitals: (_) => const ViewAllHospitalsScreen(),
    consultationReprint: (_) => const ConsultationReprintScreen(),
    diagnostics: (_) => const DiagnosticsInvoiceScreen(),
    diagnosticsReturn: (_) => const DiagnosticsInvoiceReturnScreen(),
    diagnosticsDue: (_) => const DiagnosticsDueCollectionScreen(),
    diagnosticsReprint: (_) => const DiagnosticsReprintScreen(),
    opd: (_) => const OpdInvoiceScreen(),
    opdDue: (_) => const OpdDueCollectionScreen(),
    opdReprint: (_) => const OpdReprintScreen(),
    investigation: (_) => const InvestigationReportingScreen(),
    inventory: (_) => const InventoryScreen(),
    inventoryStockIn: (_) => const InventoryStockInScreen(),
    inventoryStockOut: (_) => const InventoryStockOutScreen(),
    inventoryStockAdjustment: (_) => const InventoryStockAdjustmentScreen(),
    inventoryStockExpiry: (_) => const InventoryStockExpiryScreen(),
    inventoryStockDamage: (_) => const InventoryStockDamageScreen(),
    inventoryStockList: (_) => const InventoryStockListScreen(),
    pharmacy: (_) => const PharmacyScreen(),
    pharmacySales: (_) => const PharmacySalesScreen(),
    pharmacyDue: (_) => const PharmacyDueCollectionScreen(),
    pharmacyStockIn: (_) => const PharmacyStockInScreen(),
    pharmacyReturn: (_) => const PharmacyMedicineReturnScreen(),
    users: (_) => const UsersScreen(),
    doctorUsers: (_) => const DoctorUsersScreen(),
    labIncharge: (_) => const LabInchargeScreen(),
    labInchargeUsers: (_) => const LabInchargeUsersScreen(),
    pcUsers: (_) => const PcScreen(),
    adminUsers: (_) => const UsersScreen(),
    userRoles: (_) => const UserRolesScreen(),
    accountsVoucherPosting: (_) => const VoucherPostingScreen(),
    configPrefix: (_) => const ConfigPrefixScreen(),
    configInvoiceTemplate: (_) => const ConfigInvoiceTemplateScreen(),
    configRole: (_) => const ConfigRoleScreen(),
    configDisplay: (_) => const ConfigDisplayScreen(),
    configReportTemplate: (_) => const ConfigReportTemplateScreen(),
    configDepartment: (_) => const ConfigDepartmentScreen(),
    configCollectionKit: (_) => const ConfigCollectionKitScreen(),
    configCategory: (_) => const ConfigCategoryScreen(),
    configLabTest: (_) => const ConfigLabTestScreen(),
    configOpdService: (_) => const ConfigOpdServiceScreen(),
    configHeadOfAccount: (_) => const ConfigHeadOfAccountScreen(),
    configInventoryItems: (_) => const ConfigInventoryItemsScreen(),
    configPharmacySuppliers: (_) => const ConfigPharmacySuppliersScreen(),
    configPharmacyMedicineGroups: (_) =>
        const ConfigPharmacyMedicineGroupsScreen(),
    configPharmacyMedicines: (_) => const ConfigPharmacyMedicinesScreen(),
    configHospitalBeds: (_) => const ConfigHospitalBedsScreen(),
    configHospitalServices: (_) => const ConfigHospitalServicesScreen(),
    userProfile: (_) => const UserProfileScreen(),
    renew: (_) => const RenewScreen(),
    laboratory: (_) => const LaboratoryScreen(),
    reports: (_) => const ReportsScreen(),
    hospitalAdmission: (_) => const HospitalAdmissionScreen(),
    hospitalBedChange: (_) => const HospitalBedChangeScreen(),
    hospitalAdvanceCollection: (_) => const HospitalAdvanceCollectionScreen(),
    hospitalProcedureEntry: (_) => const HospitalProcedureEntryScreen(),
    hospitalReleases: (_) => const HospitalReleasesScreen(),
    hospitalDueCollection: (_) => const HospitalDueCollectionScreen(),
    hospitalBedInfo: (_) => const HospitalBedInfoScreen(),
  };
}
