import 'dart:async';
import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'routes/routes.dart';
import 'services/patient_sync_service.dart';
import 'services/patient_realtime_service.dart';
import 'services/invoice_template_sync_service.dart';
import 'widgets/messaging_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Start background services without awaiting them to avoid hanging the UI thread on startup.
  PatientSyncService.instance.start();
  InvoiceTemplateSyncService.instance.start();
  unawaited(PatientRealtimeService.instance.start());

  runApp(const HospitalApp());
}

class HospitalApp extends StatelessWidget {
  const HospitalApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      title: 'Your Hospital (Support: 01580454745)',
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.dashboard,
      theme: AppTheme.light,
      builder: (context, child) {
        return MessagingOverlay(child: child!);
      },
    );
  }
}
