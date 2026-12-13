import '../routes/routes.dart';
import 'auth_utils.dart';

const Map<String, String> routeToPermission = {
  AppRoutes.editInvoice: 'edit_invoice_reg.access',
  AppRoutes.consultation: 'consultant_ticket.access',
  AppRoutes.diagnostics: 'diagnostics.access',
  AppRoutes.opd: 'opd.access',
  AppRoutes.config: 'config.access',
  AppRoutes.inventory: 'inventory.access',
  AppRoutes.pharmacy: 'pharmacy.access',
  AppRoutes.laboratory: 'laboratory.access',
  AppRoutes.reports: 'report.access',
  AppRoutes.users: 'admin.access',
  // Add more as needed
};

Future<bool> canAccessRoute(String route) async {
  if (!routeToPermission.containsKey(route)) {
    return true; // null route or unknown
  }
  final perm = routeToPermission[route]!;
  return await AuthUtils.hasPermission(perm);
}
