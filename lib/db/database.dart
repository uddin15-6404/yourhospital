import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'database_writes.dart';
import 'migrations/v1.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _db;
  Completer<Database>? _openCompleter;

  Future<Database> open() async {
    if (_db != null) return _db!;
    if (_openCompleter != null) return _openCompleter!.future;

    _openCompleter = Completer<Database>();
    try {
      final dbPath = await _resolveDbPath();
      final db = sqlite3.open(dbPath);
      db.execute('PRAGMA foreign_keys = ON;');
      db.execute('PRAGMA journal_mode = WAL;');
      db.execute('PRAGMA busy_timeout = 5000;');
      V1Migration.up(db);
      _db = db;
      _openCompleter!.complete(db);
      _openCompleter = null;
      return db;
    } catch (e) {
      _openCompleter!.completeError(e);
      _openCompleter = null;
      rethrow;
    }
  }

  Future<String> _resolveDbPath() async {
    final dbFileName = 'hospital.db';

    final appDir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(appDir.path, 'databases'));
    if (!await dbDir.exists()) {
      await dbDir.create(recursive: true);
    }
    return p.join(dbDir.path, dbFileName);
  }

  DatabaseWriteHelper _writer(Database db) => DatabaseWriteHelper(db);

  Future<void> close() async {
    _db?.dispose();
    _db = null;
  }

  Future<List<(String, String, String, String, String)>>
  getPatientTuples() async {
    final db = await open();
    final rows = db.select('''
      SELECT
        COALESCE(name, '') AS name,
        COALESCE(phone, '') AS phone,
        patient_id,
        COALESCE(address, '') AS address,
        COALESCE(dob, '') AS dob
      FROM patients
      WHERE deleted_at IS NULL
      ORDER BY id DESC
    ''');

    return rows
        .map(
          (r) => (
            (r['name'] as String?) ?? '',
            (r['phone'] as String?) ?? '',
            (r['patient_id'] as String?) ?? '',
            (r['address'] as String?) ?? '',
            (r['dob'] as String?) ?? '',
          ),
        )
        .toList();
  }

  Future<Map<String, Object?>?> getPatientByPatientId(String patientId) async {
    final db = await open();
    final rows = db.select(
      '''
      SELECT
        patient_id,
        reg_date,
        name,
        address,
        phone,
        dob,
        gender,
        blood_group,
        reg_fee,
        patient_type,
        created_by,
        updated_by,
        created_at,
        updated_at,
        deleted_at
      FROM patients
      WHERE patient_id = ?
      LIMIT 1
      ''',
      [patientId],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> upsertConsultantInvoiceLocal({
    required String invoiceNo,
    required String patientCode,
    required String doctorCode,
    String? pcCode,
    String? ticketNo,
    String? ticketStatus,
    String? patientType,
    required int totalAmount,
    required int payableAmount,
    required int initialPaidAmount,
    required int paidAmount,
    required int dueAmount,
    required int dueCollection,
    String? comment,
  }) async {
    _writer(await open()).upsertConsultantInvoiceLocal(
      invoiceNo: invoiceNo,
      patientCode: patientCode,
      doctorCode: doctorCode,
      pcCode: pcCode,
      ticketNo: ticketNo,
      ticketStatus: ticketStatus,
      patientType: patientType,
      totalAmount: totalAmount,
      payableAmount: payableAmount,
      initialPaidAmount: initialPaidAmount,
      paidAmount: paidAmount,
      dueAmount: dueAmount,
      dueCollection: dueCollection,
      comment: comment,
    );
  }

  Future<Map<String, dynamic>?> getInvoiceTemplateByType(String type) async {
    final db = await open();
    final rows = db.select(
      'SELECT * FROM invoice_templates WHERE type = ? LIMIT 1',
      [type],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Map<String, Object?>>> getPendingSyncQueue({
    int limit = 50,
  }) async {
    final db = await open();
    final rows = db.select(
      '''
      SELECT * FROM sync_queue
      WHERE status = 'pending'
      ORDER BY id ASC
      LIMIT ?
      ''',
      [limit],
    );
    return rows.map((r) => r).toList();
  }

  Future<void> markSyncQueueDone(int id) async {
    _writer(await open()).markSyncQueueDone(id);
  }

  Future<void> markSyncQueueFailed(int id, String errorText) async {
    _writer(await open()).markSyncQueueFailed(id, errorText);
  }

  Future<String?> getSyncState(String key) async {
    final db = await open();
    final rows = db.select(
      'SELECT value FROM sync_state WHERE key = ? LIMIT 1',
      [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setSyncState(String key, String value) async {
    _writer(await open()).setSyncState(key, value);
  }

  Future<void> applyServerPatient(Map<String, dynamic> patient) async {
    _writer(await open()).applyServerPatient(patient);
  }

  Future<void> applyServerConsultantInvoice(
    Map<String, dynamic> invoice,
  ) async {
    _writer(await open()).applyServerConsultantInvoice(invoice);
  }

  Future<void> saveInvoiceTemplate(Map<String, dynamic> t) async {
    _writer(await open()).saveInvoiceTemplate(t);
  }

  Future<int> getPendingSyncCount() async {
    final db = await open();
    final row = db
        .select(
          'SELECT COUNT(*) as c FROM sync_queue WHERE status = \'pending\'',
        )
        .first;
    return row['c'] as int;
  }

  Future<List<Map<String, Object?>>> getPatientsForList() async {
    final db = await open();
    final rows = db.select('''
      SELECT
        patient_id,
        reg_date,
        name,
        address,
        phone,
        dob,
        gender,
        blood_group,
        reg_fee,
        deleted_at
      FROM patients
      ORDER BY id DESC
    ''');
    return rows.map((r) => r).toList();
  }

  Future<void> setPatientArchived(String patientId, bool archived) async {
    _writer(await open()).setPatientArchived(patientId, archived);
  }

  Future<void> seedPatientsIfEmpty() async {
    _writer(await open()).seedPatientsIfEmpty();
  }

  Future<String> generatePatientId() async {
    final db = await open();
    final now = DateTime.now();
    final yy = (now.year % 100).toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    final prefix = 'P-$yy$mm$dd-';

    final rows = db.select(
      'SELECT patient_id FROM patients WHERE patient_id LIKE ? ORDER BY patient_id DESC LIMIT 1',
      ['$prefix%'],
    );

    int nextNum = 1;
    if (rows.isNotEmpty) {
      final lastId = rows.first['patient_id'] as String;
      final numPart = lastId.substring(prefix.length);
      final num = int.tryParse(numPart) ?? 0;
      nextNum = num + 1;
    }

    return '$prefix${nextNum.toString().padLeft(3, '0')}';
  }
}
