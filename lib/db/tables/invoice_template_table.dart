class InvoiceTemplateTable {
  static const String tableName = 'invoice_templates';

  static const String createTable = '''
    CREATE TABLE IF NOT EXISTS $tableName (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      type TEXT NOT NULL UNIQUE,
      background_path TEXT,
      page_size TEXT NOT NULL DEFAULT 'A4',
      updated_at TEXT
    );
  ''';
}