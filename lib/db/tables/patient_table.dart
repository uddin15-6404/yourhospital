class PatientTable {
  static const String tableName = 'patients';

  static const String createTable = '''
    CREATE TABLE IF NOT EXISTS $tableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      patient_id TEXT NOT NULL UNIQUE,
      reg_date TEXT NOT NULL,
      name TEXT,
      address TEXT,
      phone TEXT,
      dob TEXT,
      gender TEXT,
      blood_group TEXT,
      reg_fee INTEGER,
      patient_type TEXT,
      created_by INTEGER,
      updated_by INTEGER,
      created_at TEXT,
      updated_at TEXT,
      deleted_at TEXT
    );
  ''';

  static const String createIndexes = '''
    CREATE INDEX IF NOT EXISTS idx_patients_name ON $tableName(name);
    CREATE INDEX IF NOT EXISTS idx_patients_phone ON $tableName(phone);
    CREATE INDEX IF NOT EXISTS idx_patients_created_by ON $tableName(created_by);
    CREATE INDEX IF NOT EXISTS idx_patients_reg_date ON $tableName(reg_date);
    CREATE INDEX IF NOT EXISTS idx_patients_created_at ON $tableName(created_at);
    CREATE INDEX IF NOT EXISTS idx_patients_updated_at ON $tableName(updated_at);
    CREATE INDEX IF NOT EXISTS idx_patients_updated_by ON $tableName(updated_by);
  ''';
}