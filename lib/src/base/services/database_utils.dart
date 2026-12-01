// PERCORSO: lib/src/base/services/database_utils.dart
import 'package:sqflite/sqflite.dart';

class DatabaseUtils {
  DatabaseUtils._();


  static const int currentVersion = 3;

  static final Map<int, Future<void> Function(Database db)> _migrations = {
    1: _v1CreaLogs,
    2: _v2AggiungiColonna,
    3: _v3CreaCache,
  };


  static Future<void> firstInit(Database db, int version) =>
      _migrate(db, 0, version);


  static Future<void> onUpgrade(Database db, int oldVersion, int newVersion) =>
      _migrate(db, oldVersion, newVersion);

  static Future<void> _migrate(Database db, int from, int to) async {
    for (var v = from + 1; v <= to; v++) {
      final step = _migrations[v];
      if (step == null) {
        throw StateError('Nessuna migrazione definita per la versione $v');
      }
      await step(db);
    }
  }



  static Future<void> _v1CreaLogs(Database db) => db.execute('''
      create table if not exists logs (
      id integer primary key autoincrement,
      level text, message text,
      error text, stacktrace text, time integer
      )''');

  static Future<void> _v2AggiungiColonna(Database db) =>
      db.execute('alter table logs add column newColumn text');

  static Future<void> _v3CreaCache(Database db) async {
    await db.execute('''
      create table if not exists cache (
      id integer primary key autoincrement,
      scope text not null,
      item_key text not null,
      payload text not null,
      fetched_at integer not null
      )''');
    await db.execute(
        'create index if not exists idx_cache_scope on cache (scope)');
  }
}