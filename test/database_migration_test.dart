import 'dart:io';

import 'package:compito15/src/base/services/database_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;
  Database? database;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('migrazione_');
    databasePath = p.join(tempDirectory.path, 'test.db');
  });

  tearDown(() async {
    await database?.close();
    database = null;
    await tempDirectory.delete(recursive: true);
  });

  Future<List<String>> columns(Database db, String table) async {
    final info = await db.rawQuery('pragma table_info($table)');
    return info.map((row) => row['name'] as String).toList()..sort();
  }

  test('aggiorna da v1 alla versione corrente preservando i log', () async {
    database = await openDatabase(
      databasePath,
      version: 1,
      onCreate: DatabaseUtils.firstInit,
    );
    await database!.insert('logs', {'message': 'prima'});
    await database!.close();
    database = null;

    database = await openDatabase(
      databasePath,
      version: DatabaseUtils.currentVersion,
      onUpgrade: DatabaseUtils.onUpgrade,
    );

    final logs = await database!.query('logs');
    expect(logs, hasLength(1));
    expect(logs.single['message'], 'prima');
    expect(await columns(database!, 'logs'), contains('newColumn'));
    expect(
      await columns(database!, 'cache'),
      ['fetched_at', 'id', 'item_key', 'payload', 'scope'],
    );

    final indexes = await database!.rawQuery("pragma index_list('cache')");
    expect(indexes.map((row) => row['name']), contains('idx_cache_scope'));
  });

  test('crea tutte le tabelle su un database nuovo', () async {
    database = await openDatabase(
      databasePath,
      version: DatabaseUtils.currentVersion,
      onCreate: DatabaseUtils.firstInit,
    );

    expect(await columns(database!, 'logs'), contains('newColumn'));
    expect(
      await columns(database!, 'cache'),
      ['fetched_at', 'id', 'item_key', 'payload', 'scope'],
    );
  });
}
