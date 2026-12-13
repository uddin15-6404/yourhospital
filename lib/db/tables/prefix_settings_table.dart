class PrefixSettingsTable {
  static const String tableName = 'prefix_settings';

  static const String createTable = '''
    CREATE TABLE IF NOT EXISTS $tableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      module TEXT NOT NULL,
      prefix TEXT NOT NULL,
      format TEXT NOT NULL,
      reset_rule TEXT NOT NULL DEFAULT 'monthly',
      options_json TEXT,
      current_number INTEGER DEFAULT 0,
      updated_at TEXT,
      UNIQUE(module, prefix)
    );
  ''';
}