import 'package:sqlite3/sqlite3.dart';

class DatabaseWriteHelper {
  DatabaseWriteHelper(this.db);

  final Database db;

  String _nowIso() => DateTime.now().toIso8601String();

  void upsertConsultantInvoiceLocal({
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
  }) {
    final nowIso = _nowIso();

    db.execute(
      '''
      INSERT INTO consultant_invoices (
        invoice_no, patient_code, doctor_code, pc_code, ticket_no, ticket_status, patient_type,
        total_amount, payable_amount, initial_paid_amount, paid_amount, due_amount, due_collection,
        comment, updated_at
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(invoice_no) DO UPDATE SET
        patient_code = excluded.patient_code,
        doctor_code = excluded.doctor_code,
        pc_code = excluded.pc_code,
        ticket_no = excluded.ticket_no,
        ticket_status = excluded.ticket_status,
        patient_type = excluded.patient_type,
        total_amount = excluded.total_amount,
        payable_amount = excluded.payable_amount,
        initial_paid_amount = excluded.initial_paid_amount,
        paid_amount = excluded.paid_amount,
        due_amount = excluded.due_amount,
        due_collection = excluded.due_collection,
        comment = excluded.comment,
        updated_at = excluded.updated_at
      ''',
      [
        invoiceNo,
        patientCode,
        doctorCode,
        pcCode,
        ticketNo,
        ticketStatus,
        patientType,
        totalAmount,
        payableAmount,
        initialPaidAmount,
        paidAmount,
        dueAmount,
        dueCollection,
        comment,
        nowIso,
      ],
    );
  }

  void markSyncQueueDone(int id) {
    db.execute(
      'UPDATE sync_queue SET status = \'done\', updated_at = ? WHERE id = ?',
      [_nowIso(), id],
    );
  }

  void markSyncQueueFailed(int id, String errorText) {
    db.execute(
      'UPDATE sync_queue SET status = \'failed\', last_error = ?, updated_at = ? WHERE id = ?',
      [errorText, _nowIso(), id],
    );
  }

  void setSyncState(String key, String value) {
    db.execute('INSERT OR REPLACE INTO sync_state (key, value) VALUES (?, ?)', [
      key,
      value,
    ]);
  }

  void applyServerPatient(Map<String, dynamic> patient) {
    final nowIso = _nowIso();
    db.execute(
      '''
      INSERT INTO patients (
        patient_id, reg_date, name, address, phone, dob, gender, blood_group, reg_fee, patient_type,
        created_at, updated_at
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(patient_id) DO UPDATE SET
        reg_date = excluded.reg_date,
        name = excluded.name,
        address = excluded.address,
        phone = excluded.phone,
        dob = excluded.dob,
        gender = excluded.gender,
        blood_group = excluded.blood_group,
        reg_fee = excluded.reg_fee,
        patient_type = excluded.patient_type,
        updated_at = excluded.updated_at
      ''',
      [
        patient['patient_id'],
        patient['reg_date'],
        patient['name'],
        patient['address'],
        patient['phone'],
        patient['dob'],
        patient['gender'],
        patient['blood_group'],
        patient['reg_fee'],
        patient['patient_type'],
        nowIso,
        nowIso,
      ],
    );
  }

  void applyServerConsultantInvoice(Map<String, dynamic> invoice) {
    final nowIso = _nowIso();
    db.execute(
      '''
      INSERT INTO consultant_invoices (
        invoice_no, patient_code, doctor_code, pc_code, ticket_no, ticket_status, patient_type,
        total_amount, payable_amount, initial_paid_amount, paid_amount, due_amount, due_collection,
        comment, updated_at
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(invoice_no) DO UPDATE SET
        patient_code = excluded.patient_code,
        doctor_code = excluded.doctor_code,
        pc_code = excluded.pc_code,
        ticket_no = excluded.ticket_no,
        ticket_status = excluded.ticket_status,
        patient_type = excluded.patient_type,
        total_amount = excluded.total_amount,
        payable_amount = excluded.payable_amount,
        initial_paid_amount = excluded.initial_paid_amount,
        paid_amount = excluded.paid_amount,
        due_amount = excluded.due_amount,
        due_collection = excluded.due_collection,
        comment = excluded.comment,
        updated_at = excluded.updated_at
      ''',
      [
        invoice['invoice_no'],
        invoice['patient_code'],
        invoice['doctor_code'],
        invoice['pc_code'],
        invoice['ticket_no'],
        invoice['ticket_status'],
        invoice['patient_type'],
        invoice['total_amount'],
        invoice['payable_amount'],
        invoice['initial_paid_amount'],
        invoice['paid_amount'],
        invoice['due_amount'],
        invoice['due_collection'],
        invoice['comment'],
        nowIso,
      ],
    );
  }

  void saveInvoiceTemplate(Map<String, dynamic> template) {
    db.execute(
      '''
      INSERT OR REPLACE INTO invoice_templates (id, name, type, background_path, page_size, updated_at)
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      [
        template['id'],
        template['name'],
        template['type'],
        template['background_path'],
        template['page_size'],
        template['updated_at'],
      ],
    );
  }

  void setPatientArchived(String patientId, bool archived) {
    db.execute(
      'UPDATE patients SET deleted_at = ?, updated_at = ? WHERE patient_id = ?',
      [archived ? _nowIso() : null, _nowIso(), patientId],
    );
  }

  void seedPatientsIfEmpty() {
    final count =
        db.select('SELECT COUNT(*) as c FROM patients').first['c'] as int;
    if (count > 0) return;

    final patients = [
      {
        'patient_id': 'P-001',
        'reg_date': '2024-01-15T00:00:00.000',
        'name': 'John Doe',
        'address': '123 Main St',
        'phone': '01711-111111',
        'dob': '1990-05-20T00:00:00.000',
        'gender': 'Male',
        'blood_group': 'O+',
        'reg_fee': 500,
        'patient_type': 'New',
      },
      {
        'patient_id': 'P-002',
        'reg_date': '2024-02-10T00:00:00.000',
        'name': 'Jane Smith',
        'address': '456 Elm St',
        'phone': '01722-222222',
        'dob': '1985-08-15T00:00:00.000',
        'gender': 'Female',
        'blood_group': 'A+',
        'reg_fee': 500,
        'patient_type': 'New',
      },
    ];

    for (final patient in patients) {
      applyServerPatient(patient);
    }
  }
}
