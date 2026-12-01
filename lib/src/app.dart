import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'base/services/database_utils.dart';

const _dbName = 'app.db';

Future<Database> apriDatabase() async {
  return openDatabase(
    p.join(await getDatabasesPath(), _dbName),
    version: DatabaseUtils.currentVersion, // una sola fonte di verità
    onCreate: DatabaseUtils.firstInit,
    onUpgrade: DatabaseUtils.onUpgrade,
  );
}