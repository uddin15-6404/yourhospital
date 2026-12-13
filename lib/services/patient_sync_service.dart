import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../db/database.dart';
import 'patient_api.dart';
import 'consultant_invoice_api.dart';

class PatientSyncService {
  PatientSyncService._();

  static final PatientSyncService instance = PatientSyncService._();

  final PatientApi _api = PatientApi();
  final ConsultantInvoiceApi _consultApi = ConsultantInvoiceApi();
  Timer? _timer;
  bool _running = false;

  void start({Duration interval = const Duration(seconds: 8)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => syncOnce());
    // fire immediately
    unawaited(syncOnce());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> syncOnce() async {
    if (_running) return;
    _running = true;
    try {
      await DatabaseHelper.instance.open();
      await _pushPending();
      await _pullChanges();
      await pullConsultantInvoiceChanges();
    } finally {
      _running = false;
    }
  }

  Future<void> _pushPending() async {
    final items = await DatabaseHelper.instance.getPendingSyncQueue(limit: 50);
    for (final item in items) {
      final id = (item['id'] as int?) ?? -1;
      if (id < 0) continue;
      final entity = (item['entity'] as String?) ?? '';
      final op = (item['op'] as String?) ?? '';
      final payloadJson = (item['payload_json'] as String?) ?? '{}';
      try {
        final payload = (jsonDecode(payloadJson) as Map).cast<String, dynamic>();
        if (entity == 'patient') {
          if (op == 'upsert') {
            await _api.upsertPatient(payload);
          } else if (op == 'archive') {
            final pid = (payload['patient_id'] ?? '').toString();
            final archived = payload['archived'] == true;
            if (pid.isNotEmpty) {
              await _api.archivePatient(patientId: pid, archived: archived);
            }
          }
        } else if (entity == 'consultant_invoice') {
          if (op == 'upsert') {
            await _consultApi.upsert(payload);
          } else if (op == 'archive') {
            final no = (payload['invoice_no'] ?? '').toString();
            final archived = payload['archived'] == true;
            if (no.isNotEmpty) {
              await _consultApi.archive(invoiceNo: no, archived: archived);
            }
          }
        }
        await DatabaseHelper.instance.markSyncQueueDone(id);
      } catch (e) {
        final errorText = _toSyncError(e);
        await DatabaseHelper.instance.markSyncQueueFailed(id, errorText);
      }
    }
  }

  Future<void> _pullChanges() async {
    final since =
        await DatabaseHelper.instance.getSyncState('patients_last_since') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toIso8601String();

    try {
      final res = await _api.getChanges(sinceRfc3339: since, limit: 200);
      final changes = res['changes'];
      if (changes is List) {
        for (final c in changes) {
          if (c is Map) {
            await DatabaseHelper.instance.applyServerPatient(
              c.cast<String, dynamic>(),
            );
          }
        }
      }
      final nextSince = res['next_since']?.toString();
      if (nextSince != null && nextSince.isNotEmpty) {
        await DatabaseHelper.instance.setSyncState('patients_last_since', nextSince);
      }
    } catch (_) {
      // Offline or server error: ignore, we'll retry next cycle.
    }
  }

  Future<void> pullConsultantInvoiceChanges() async {
    final since =
        await DatabaseHelper.instance.getSyncState('consultant_invoices_last_since') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toIso8601String();
    try {
      final res = await _consultApi.getChanges(sinceRfc3339: since, limit: 200);
      final changes = res['changes'];
      if (changes is List) {
        for (final c in changes) {
          if (c is Map) {
            await DatabaseHelper.instance.applyServerConsultantInvoice(
              c.cast<String, dynamic>(),
            );
          }
        }
      }
      final nextSince = res['next_since']?.toString();
      if (nextSince != null && nextSince.isNotEmpty) {
        await DatabaseHelper.instance.setSyncState(
          'consultant_invoices_last_since',
          nextSince,
        );
      }
    } catch (_) {}
  }
}

String _toSyncError(Object e) {
  if (e is DioException) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    return 'DioException(status=$status): ${data ?? e.message}';
  }
  return e.toString();
}

