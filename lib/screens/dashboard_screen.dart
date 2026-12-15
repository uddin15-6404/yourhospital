import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../core/theme.dart';
import '../routes/routes.dart';
import '../../services/auth_utils.dart';
import '../db/database.dart';

const _bg = Color(0xFFF4F7FB);
const _primary = Color(0xFF0D7C71);

// TEMPORARY (design work without the backend): shows every dashboard item.
// Set back to false to restore permission checks.
const _skipPermissionCheck = true;

class _DashboardAccessData {
  const _DashboardAccessData({
    required this.userName,
    required this.profilePic,
    required this.roles,
    required this.permissions,
    required this.hospitalUid,
  });

  final String userName;
  final String? profilePic;
  final List<String> roles;
  final Set<String> permissions;
  final String hospitalUid;
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.userName = 'Ariyan'});

  final String userName;

  Stream<int> _pendingQueueStream() async* {
    while (true) {
      try {
        final count = await DatabaseHelper.instance.getPendingSyncCount();
        yield count;
      } catch (_) {
        yield 0;
      }
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  Future<_DashboardAccessData> _loadAccessData() async {
    final fetchedUserName = await AuthUtils.getUserName();
    final profilePic = await AuthUtils.getProfilePic();
    final roles = await AuthUtils.getRoles();
    final permissions = await AuthUtils.getPermissions();
    final hospitalUid = await AuthUtils.getHospitalUid();
    return _DashboardAccessData(
      userName: fetchedUserName.isNotEmpty ? fetchedUserName : userName,
      profilePic: profilePic,
      roles: roles,
      permissions: permissions.toSet(),
      hospitalUid: hospitalUid,
    );
  }

  String? _resolveProfilePicUrl(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = ApiClient().raw.options.baseUrl;
    if (trimmed.startsWith('/')) {
      return base + trimmed;
    }
    return '$base/$trimmed';
  }

  @override
  Widget build(BuildContext context) {
    const firstRowItems =
        <({IconData icon, String title, String? route, String? permission})>[
          (
            icon: Icons.edit_note_rounded,
            title: 'Edit Invoice\n& Reg',
            route: AppRoutes.editInvoice,
            permission: 'edit_invoice_reg.access',
          ),
          (
            icon: Icons.confirmation_num_rounded,
            title: 'Consultant \n /Ticket',
            route: AppRoutes.consultation,
            permission: 'consultant_ticket.access',
          ),
          (
            icon: Icons.local_hospital_rounded,
            title: 'Hospital',
            route: AppRoutes.hospitalAdmission,
            permission: 'hospital.access',
          ),
          (
            icon: Icons.biotech_rounded,
            title: 'Diagnostics',
            route: AppRoutes.diagnostics,
            permission: 'diagnostics.access',
          ),
          (
            icon: Icons.medical_services_rounded,
            title: 'OPD',
            route: AppRoutes.opd,
            permission: 'opd.access',
          ),
        ];
    const secondRowItems =
        <({IconData icon, String title, String? route, String? permission})>[
          (
            icon: Icons.assignment_turned_in_rounded,
            title: 'Investigation\nReporting',
            route: AppRoutes.investigation,
            permission: 'investigation_reporting.access',
          ),
          (
            icon: Icons.inventory_2_rounded,
            title: 'Inventory',
            route: null,
            permission: 'inventory.access',
          ),
          (
            icon: Icons.local_pharmacy_rounded,
            title: 'Pharmacy',
            route: null,
            permission: 'pharmacy.access',
          ),
          (
            icon: Icons.science_rounded,
            title: 'Laboratory',
            route: null,
            permission: 'laboratory.access',
          ),
          (
            icon: Icons.account_balance_wallet_rounded,
            title: 'Accounts',
            route: null,
            permission: 'accounts.access',
          ),
        ];
    const thirdRowItems =
        <({IconData icon, String title, String? route, String? permission})>[
          (
            icon: Icons.local_hospital_outlined,
            title: 'Doctor',
            route: AppRoutes.doctorUsers,
            permission: 'doctor.access',
          ),
          (
            icon: Icons.science_outlined,
            title: 'Lab Incharge',
            route: AppRoutes.labIncharge,
            permission: 'lab_staff.access',
          ),
          (
            icon: Icons.computer_rounded,
            title: 'PC',
            route: AppRoutes.pcUsers,
            permission: 'pc.access',
          ),
          (
            icon: Icons.admin_panel_settings_rounded,
            title: 'Users',
            route: AppRoutes.users,
            permission: 'admin.access',
          ),
        ];
    const fourthRowItems =
        <({IconData icon, String title, String? route, String? permission})>[
          (
            icon: Icons.assessment_rounded,
            title: 'Report',
            route: AppRoutes.reports,
            permission: 'report.access',
          ),
          (
            icon: Icons.settings_rounded,
            title: 'Hospital Config',
            route: AppRoutes.config,
            permission: 'config.access',
          ),
        ];

    return FutureBuilder<_DashboardAccessData>(
      future: _loadAccessData(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: _bg,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final accessData = snapshot.data!;
        bool canShow(String? permission) =>
            _skipPermissionCheck ||
            permission == null ||
            accessData.permissions.contains(permission);

        final filteredFirstRowItems = firstRowItems
            .where((item) => canShow(item.permission))
            .toList();
        final filteredSecondRowItems = secondRowItems
            .where((item) => canShow(item.permission))
            .toList();
        final filteredThirdRowItems = thirdRowItems
            .where((item) => canShow(item.permission))
            .toList();
        final filteredFourthRowItems = fourthRowItems
            .where((item) => canShow(item.permission))
            .toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isSmall = width < 600;
            final spacing = isSmall ? 7.0 : 10.0;
            final itemWidth = isSmall ? 106.0 : 118.0;
            final horizontalPadding = isSmall ? 12.0 : 20.0;
            const verticalPadding = 16.0;
            final dashboardContent = SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (verticalPadding * 2),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isSmall ? width : 1080,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.userProfile),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 4,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: isSmall ? 32 : 38,
                                        height: isSmall ? 32 : 38,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: _primary.withValues(
                                              alpha: 0.2,
                                            ),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: ClipOval(
                                          child: _resolveProfilePicUrl(
                                                    accessData.profilePic,
                                                  ) !=
                                                  null
                                              ? Image.network(
                                                  _resolveProfilePicUrl(
                                                    accessData.profilePic,
                                                  )!,
                                                  width: isSmall ? 32 : 38,
                                                  height: isSmall ? 32 : 38,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (context, error, stack) =>
                                                          Image.asset(
                                                    'assets/img/profile_avatar.png',
                                                    width: isSmall ? 32 : 38,
                                                    height: isSmall ? 32 : 38,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : Image.asset(
                                                  'assets/img/profile_avatar.png',
                                                  width: isSmall ? 32 : 38,
                                                  height: isSmall ? 32 : 38,
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: RichText(
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          text: TextSpan(
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w700,
                                              fontSize: isSmall ? 14 : 15,
                                              color: Colors.black87,
                                            ),
                                            children: [
                                              const TextSpan(text: 'User: '),
                                              TextSpan(
                                                text: accessData.userName,
                                                style: const TextStyle(
                                                  decoration:
                                                      TextDecoration.underline,
                                                  decorationColor:
                                                      Colors.black87,
                                                  decorationThickness: 2.5,
                                                ),
                                              ),
                                              if (accessData
                                                  .roles
                                                  .isNotEmpty) ...[
                                                TextSpan(
                                                  text:
                                                      ' (${accessData.roles.join(', ')})',
                                                  style: GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: isSmall ? 12 : 13,
                                                    color: _primary,
                                                    decoration:
                                                        TextDecoration.none,
                                                  ),
                                                ),
                                              ],
                                              if (accessData
                                                  .hospitalUid
                                                  .isNotEmpty) ...[
                                                const TextSpan(
                                                  text: ' - ',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w400,
                                                    decoration:
                                                        TextDecoration.none,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: accessData.hospitalUid,
                                                  style: GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: isSmall ? 12 : 13,
                                                    color: _primary,
                                                    decoration:
                                                        TextDecoration.none,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.edit_note_rounded,
                                        size: 18,
                                        color: _primary.withValues(alpha: 0.7),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),
                            _ConnectivityIndicator(isSmall: isSmall),
                            const SizedBox(width: 8),
                            _ExpirationCountdown(isSmall: isSmall),
                            const SizedBox(width: 8),
                            StreamBuilder<int>(
                              stream: _pendingQueueStream(),
                              builder: (context, snap) {
                                final pending = snap.data ?? 0;
                                final hasPending = pending > 0;
                                final statusText = hasPending
                                    ? 'Pending: $pending'
                                    : 'Synced';
                                final statusBg = hasPending
                                    ? const Color(0xFFFFE5CC)
                                    : const Color(0xFFDDF5E6);
                                final statusFg = hasPending
                                    ? const Color(0xFFB45F06)
                                    : const Color(0xFF1B7F3B);
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusBg,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Text(
                                    statusText,
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w700,
                                      fontSize: isSmall ? 13 : 14,
                                      color: statusFg,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () async {
                                await AuthUtils.logout();
                                if (!context.mounted) return;
                                Navigator.of(
                                  context,
                                ).pushReplacementNamed(AppRoutes.login);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE53935), // Primary Red
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(
                                    color: const Color(0xFFB71C1C), // Dark Rim
                                    width: 1.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(
                                        0xFFB71C1C,
                                      ), // Bottom 3D Depth
                                      offset: Offset(0, 4),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons
                                            .login_rounded, // Better match for the "door" icon
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Logout',
                                      style: GoogleFonts.manrope(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: isSmall ? 14 : 16,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isSmall ? 10 : 16),
                        if (filteredFirstRowItems.isNotEmpty)
                          _MenuRowSection(
                            isSmall: isSmall,
                            width: width,
                            horizontalPadding: horizontalPadding,
                            spacing: spacing,
                            itemWidth: itemWidth,
                            items: filteredFirstRowItems,
                            showTopBorder: true,
                            showBottomBorder: true,
                          ),
                        SizedBox(height: isSmall ? 2 : 4),
                        if (filteredSecondRowItems.isNotEmpty)
                          _MenuRowSection(
                            isSmall: isSmall,
                            width: width,
                            horizontalPadding: horizontalPadding,
                            spacing: spacing,
                            itemWidth: itemWidth,
                            items: filteredSecondRowItems,
                            showTopBorder: false,
                            showBottomBorder: true,
                          ),
                        SizedBox(height: isSmall ? 2 : 4),
                        if (filteredThirdRowItems.isNotEmpty)
                          _MenuRowSection(
                            isSmall: isSmall,
                            width: width,
                            horizontalPadding: horizontalPadding,
                            spacing: spacing,
                            itemWidth: itemWidth,
                            items: filteredThirdRowItems,
                            showTopBorder: false,
                            showBottomBorder: true,
                          ),
                        SizedBox(height: isSmall ? 2 : 4),
                        if (filteredFourthRowItems.isNotEmpty)
                          _MenuRowSection(
                            isSmall: isSmall,
                            width: width,
                            horizontalPadding: horizontalPadding,
                            spacing: spacing,
                            itemWidth: itemWidth,
                            items: filteredFourthRowItems,
                            showTopBorder: false,
                            showBottomBorder: true,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );

            return Scaffold(
              backgroundColor: _bg,
              body: SafeArea(child: dashboardContent),
            );
          },
        );
      },
    );
  }
}

class _ConnectivityIndicator extends StatefulWidget {
  const _ConnectivityIndicator({required this.isSmall});
  final bool isSmall;

  @override
  State<_ConnectivityIndicator> createState() => _ConnectivityIndicatorState();
}

class _ConnectivityIndicatorState extends State<_ConnectivityIndicator>
    with SingleTickerProviderStateMixin {
  bool _isOnline = true; // Assume online initially
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  Timer? _checkTimer;
  late AnimationController _blinkController;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _checkConnectivity();
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      _checkConnectivity();
    });
    // Periodically check every 10 seconds to ensure status is accurate
    _checkTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkConnectivity();
    });
  }

  Future<void> _checkConnectivity() async {
    // Even if connectivity_plus says no network, we verify by looking up a host
    // because connectivity_plus can sometimes be inaccurate on Desktop/Web.
    bool hasInternet = await _verifyActualInternet();

    // If host lookup fails but connectivity_plus says we have network,
    // we trust the host lookup (no actual internet).
    // If host lookup succeeds but connectivity_plus says no network,
    // we trust the host lookup (we have internet).

    if (mounted) {
      setState(() {
        _isOnline = hasInternet;
      });
    }
  }

  Future<bool> _verifyActualInternet() async {
    if (kIsWeb) {
      try {
        // For web, we can try a simple HEAD request to a reliable endpoint
        final dio = Dio(
          BaseOptions(connectTimeout: const Duration(seconds: 3)),
        );
        await dio.get(
          'https://www.google.com',
          options: Options(method: 'HEAD'),
        );
        return true;
      } catch (_) {
        return false;
      }
    } else {
      try {
        // For mobile/desktop, InternetAddress.lookup is very reliable
        final result = await InternetAddress.lookup(
          'google.com',
        ).timeout(const Duration(seconds: 3));
        return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      } catch (_) {
        return false;
      }
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _checkTimer?.cancel();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color = _isOnline ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _blinkController,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            _isOnline ? Icons.wifi : Icons.wifi_off,
            color: color.withValues(alpha: 0.8),
            size: widget.isSmall ? 14 : 16,
          ),
        ],
      ),
    );
  }
}

class _MenuRowSection extends StatelessWidget {
  const _MenuRowSection({
    required this.isSmall,
    required this.width,
    required this.horizontalPadding,
    required this.spacing,
    required this.itemWidth,
    required this.items,
    this.showTopBorder = true,
    this.showBottomBorder = true,
  });

  final bool isSmall;
  final double width;
  final double horizontalPadding;
  final double spacing;
  final double itemWidth;
  final List<({IconData icon, String title, String? route, String? permission})>
  items;
  final bool showTopBorder;
  final bool showBottomBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: showTopBorder
                ? _primary.withValues(alpha: 0.3)
                : Colors.transparent,
            width: showTopBorder ? 2 : 0,
          ),
          bottom: BorderSide(
            color: showBottomBorder
                ? _primary.withValues(alpha: 0.3)
                : Colors.transparent,
            width: showBottomBorder ? 2 : 0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: (isSmall ? width : 1080) - (horizontalPadding * 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) SizedBox(width: spacing),
                SizedBox(
                  width: itemWidth,
                  child: _DashboardItem(
                    icon: items[i].icon,
                    title: items[i].title,
                    routeName: items[i].route,
                    compact: isSmall,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? routeName;
  final bool compact;

  const _DashboardItem({
    required this.icon,
    required this.title,
    this.routeName,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 16.0 : 18.0;
    final titleSize = compact ? 11.5 : 12.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: routeName != null
            ? () => Navigator.of(context).pushNamed(routeName!)
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                spreadRadius: 0,
                offset: const Offset(0, 12),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _primary.withValues(alpha: 0.18),
                _primary.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.9),
              ],
            ),
          ),
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 8 : 10,
                vertical: compact ? 8 : 10,
              ),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _primary.withValues(alpha: 0.25),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(compact ? 7 : 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [_primary, _primary.withValues(alpha: 0.7)],
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: iconSize,
                      color: Colors.white,
                      shadows: const [
                        Shadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: compact ? 4 : 5),
                  Flexible(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      softWrap: true,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: titleSize,
                        color: Colors.black87,
                        letterSpacing: 0.2,
                        shadows: const [
                          Shadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpirationCountdown extends StatefulWidget {
  const _ExpirationCountdown({required this.isSmall});
  final bool isSmall;

  @override
  State<_ExpirationCountdown> createState() => _ExpirationCountdownState();
}

class _ExpirationCountdownState extends State<_ExpirationCountdown> {
  late Timer _timer;
  late DateTime _expiryTime;
  Duration _timeLeft = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initExpiry();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });
  }

  Future<void> _initExpiry() async {
    final expiry = await AuthUtils.getExpiry();
    setState(() {
      if (expiry != null) {
        _expiryTime = expiry;
      } else {
        // fallback to 99 days when server did not provide expiry
        _expiryTime = DateTime.now().add(const Duration(days: 99));
      }
    });
    _updateTime();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _timeLeft = _expiryTime.difference(now);
      if (_timeLeft.isNegative) {
        _timeLeft = Duration.zero;
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDateTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");

    int days = duration.inDays;
    String hours = twoDigits(duration.inHours.remainder(24));
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));

    return "$days Days  ($hours:$minutes:$seconds)";
  }

  @override
  Widget build(BuildContext context) {
    final bool isHealthy = _timeLeft.inDays > 30;
    final Color baseColor = isHealthy ? AppColors.success : AppColors.danger;

    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.renew),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: baseColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              color: baseColor.withValues(alpha: 0.8),
              size: 16,
            ),
            const SizedBox(width: 10),
            Text(
              _formatDateTime(_timeLeft),
              style: GoogleFonts.jetBrainsMono(
                fontSize: widget.isSmall ? 12 : 13,
                fontWeight: FontWeight.w800,
                color: baseColor,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
