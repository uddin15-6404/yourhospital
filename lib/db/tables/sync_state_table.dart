class SyncStateTable {
  static const String tableName = 'sync_state';

  static const String createTable = '''
    CREATE TABLE IF NOT EXISTS $tableName (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    );
  ''';
}