import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SqfliteDatabase {
  static final SqfliteDatabase instance = SqfliteDatabase._();

  static Database? _database;

  SqfliteDatabase._();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();

    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();

    final path = join(
      dbPath,
      'subscription_control.db',
    );

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE subscriptions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,

        name TEXT NOT NULL,
        price REAL NOT NULL,
        payment_method TEXT NOT NULL,

        signed_at TEXT NOT NULL,
        renewal_day INTEGER NOT NULL,

        auto_renew INTEGER NOT NULL DEFAULT 0,

        is_paused INTEGER NOT NULL DEFAULT 0,
        paused_until TEXT,

        is_cancelled INTEGER NOT NULL DEFAULT 0,
        cancelled_at TEXT,

        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');
  }
}
