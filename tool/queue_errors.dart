import 'package:sqlite3/sqlite3.dart';

void main() {
  const dbPath = r'C:\Users\SamirAbbas\Documents\hospital.db';
  final db = sqlite3.open(dbPath);
  try {
    final rows = db.select('''
      SELECT id, entity, entity_id, op, status, retries, last_error
      FROM sync_queue
      WHERE status = 'pending'
      ORDER BY id DESC
      LIMIT 10
    ''');
    for (final r in rows) {
      // ignore: avoid_print
      print(
        'id=${r['id']} entity=${r['entity']} entity_id=${r['entity_id']} op=${r['op']} retries=${r['retries']} err=${r['last_error']}',
      );
    }
  } finally {
    db.dispose();
  }
}
