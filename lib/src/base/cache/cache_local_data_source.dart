import 'package:sqflite/sqflite.dart';

class CachedList {
  const CachedList({required this.payloads, required this.fetchedAt});

  final List<String> payloads;
  final DateTime fetchedAt;
}

class CacheLocalDataSource {
  CacheLocalDataSource(this._db);

  final Database _db;

  Future<CachedList?> readList(String scope) async {
    final rows = await _db.query(
      'cache',
      where: 'scope = ?',
      whereArgs: [scope],
      orderBy: 'id',
    );
    if (rows.isEmpty) return null;

    return CachedList(
      payloads: rows.map((row) => row['payload'] as String).toList(),
      fetchedAt: DateTime.fromMicrosecondsSinceEpoch(
        rows.first['fetched_at'] as int,
      ),
    );
  }

  Future<void> replaceList(String scope, List<String> payloads) {
    final now = DateTime.now().microsecondsSinceEpoch;
    return _db.transaction((txn) async {
      await txn.delete('cache', where: 'scope = ?', whereArgs: [scope]);
      final batch = txn.batch();
      for (var i = 0; i < payloads.length; i++) {
        batch.insert('cache', {
          'scope': scope,
          'item_key': '$i',
          'payload': payloads[i],
          'fetched_at': now,
        });
      }
      await batch.commit(noResult: true);
    });
  }
}
