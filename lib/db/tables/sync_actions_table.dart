class SyncActionsTable {
  static const String tableName = 'sync_queue';

  static const String createTable = '''
    CREATE TABLE IF NOT EXISTS $tableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      entity TEXT NOT NULL,
      entity_id TEXT NOT NULL,
      op TEXT NOT NULL,
      payload_json TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'pending',
      retries INTEGER NOT NULL DEFAULT 0,
      last_error TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT
    );
  ''';

  static const String createIndexes = '''
    CREATE INDEX IF NOT EXISTS idx_sync_queue_status ON $tableName(status, id);
  ''';
}