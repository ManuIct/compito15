// PERCORSO: test/cache_local_data_source_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:compito15/src/base/cache/cache_local_data_source.dart';
import 'package:compito15/src/base/services/database_utils.dart';

void main() {
  late Directory tmp;
  late String path;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('cache_');
    path = p.join(tmp.path, 'test.db');
  });

  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  test('se la riscrittura fallisce, la cache vecchia resta intera', () async {
    final db = await openDatabase(path,
        version: DatabaseUtils.currentVersion,
        onCreate: DatabaseUtils.firstInit);
    final local = CacheLocalDataSource(db);
    await local.replaceList('home', ['{"a":1}', '{"a":2}']);

    await expectLater(
      db.transaction((txn) async {
        await txn.delete('cache', where: 'scope = ?', whereArgs: ['home']);
        await txn.insert('cache', {'scope': 'home'}); // viola i not null → eccezione
      }),
      throwsA(anything),
    );

    expect((await local.readList('home'))!.payloads, hasLength(2)); // rollback riuscito
    await db.close();
  });
}