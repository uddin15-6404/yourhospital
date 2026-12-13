import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ServerNotificationPopup extends StatefulWidget {
  final String title;
  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  const ServerNotificationPopup({
    super.key,
    required this.title,
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String message,
    required bool isError,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    
    overlayEntry = OverlayEntry(
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                if (overlayEntry.mounted) {
                  overlayEntry.remove();
                }
              },
              child: Container(color: Colors.black.withValues(alpha: 0.1)),
            ),
          ),
          ServerNotificationPopup(
            title: title,
            message: message,
            isError: isError,
            onDismiss: () {
              if (overlayEntry.mounted) {
                overlayEntry.remove();
              }
            },
          ),
        ],
      ),
    );

    overlay.insert(overlayEntry);
  }

  @override
  State<ServerNotificationPopup> createState() => _ServerNotificationPopupState();
}

class _ServerNotificationPopupState extends State<ServerNotificationPopup> {
  Timer? _timer;
  int _secondsLeft = 3;

  @override
  void initState() {
    super.initState();
    _startCountdown(isInitial: true);
  }

  void _startCountdown({bool isInitial = false}) {
    _timer?.cancel();
    setState(() {
      _secondsLeft = isInitial ? 3 : 2;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 1) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        timer.cancel();
        widget.onDismiss();
      }
    });
  }

  void _stopCountdown() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = _secondsLeft > 2 ? 3 : 2;
    return Center(
      child: MouseRegion(
        onEnter: (_) => _stopCountdown(),
        onExit: (_) => _startCountdown(),
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: _secondsLeft / totalSeconds,
                        strokeWidth: 6,
                        backgroundColor: widget.isError
                            ? const Color(0xFFFFF1F0)
                            : const Color(0xFFF6FFED),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          widget.isError
                              ? const Color(0xFFE74A3B)
                              : const Color(0xFF1CC88A),
                        ),
                      ),
                    ),
                    Text(
                      _secondsLeft.toString(),
                      style: GoogleFonts.manrope(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: widget.isError
                            ? const Color(0xFFE74A3B)
                            : const Color(0xFF1CC88A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    color: Colors.black87,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    height: 1.4,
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
