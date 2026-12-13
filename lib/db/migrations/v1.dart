import 'package:sqlite3/sqlite3.dart';

import '../tables/invoice_template_table.dart';
import '../tables/patient_table.dart';
import '../tables/prefix_settings_table.dart';
import '../tables/sync_actions_table.dart';
import '../tables/sync_state_table.dart';

class V1Migration {
  static void up(Database db) {
    db.execute(
      'CREATE TABLE IF NOT EXISTS schema_meta (version INTEGER NOT NULL);',
    );
    final rowCount =
        (db.select('SELECT COUNT(*) AS c FROM schema_meta').first['c']
            as int?) ??
        0;
    if (rowCount == 0) {
      db.execute('INSERT INTO schema_meta(version) VALUES (0);');
    }

    final current =
        (db.select('SELECT version FROM schema_meta LIMIT 1').first['version']
            as int?) ??
        0;

    if (current < 1) {
      // V1: Patients table
      db.execute(PatientTable.createTable);
      db.execute(PatientTable.createIndexes);
      db.execute('UPDATE schema_meta SET version = 1;');
    }

    if (current < 2) {
      // V2: Sync tables
      db.execute(SyncActionsTable.createTable);
      db.execute(SyncActionsTable.createIndexes);
      db.execute(SyncStateTable.createTable);
      db.execute('UPDATE schema_meta SET version = 2;');
    }

    if (current < 3) {
      // V3: Consultant invoices
   
      db.execute('UPDATE schema_meta SET version = 3;');
    }

    if (current < 4) {
      // V4: Invoice templates
      db.execute(InvoiceTemplateTable.createTable);
      db.execute('UPDATE schema_meta SET version = 4;');
    }

    if (current < 5) {
      // V5: Prefix settings
      db.execute(PrefixSettingsTable.createTable);
      db.execute('UPDATE schema_meta SET version = 5;');
    }

    if (current < 6) {
      // V6: Seed prefix settings
      db.execute('''
         INSERT OR IGNORE INTO prefix_settings (module, prefix, format, reset_rule, current_number, updated_at)
         VALUES
           ('patient', 'P', 'prefix-yymmdd-number', 'monthly', 0, '${DateTime.now().toIso8601String()}'),
           ('consultant_invoice', 'CON', 'prefix-yymmdd-number', 'monthly', 0, '${DateTime.now().toIso8601String()}'),
           ('opd', 'OPD', 'prefix-yymmdd-number', 'monthly', 0, '${DateTime.now().toIso8601String()}');
       ''');
      db.execute('UPDATE schema_meta SET version = 6;');
    }

    if (current < 7) {
      // V7: Local sync logs
      db.execute('UPDATE schema_meta SET version = 7;');
    }

    if (current < 8) {
      // V8: Rebuild sync_state as a key/value table
      db.execute('DROP TABLE IF EXISTS ${SyncStateTable.tableName};');
      db.execute(SyncStateTable.createTable);
    }

    const schemaVersion = 8;
    if (current < schemaVersion) {
      db.execute('UPDATE schema_meta SET version = $schemaVersion;');
    }
  }
}