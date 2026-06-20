import '../database/sqflite_database.dart';
import '../models/user.dart';

class UserDao {
  final sqfliteDB = SqfliteDatabase.instance;

  Future<int> create(User user) async {
    final db = await sqfliteDB.database;

    return db.insert(
      'users',
      user.toMap(),
    );
  }

  Future<List<User>> findAll() async {
    final db = await sqfliteDB.database;

    final result = await db.query('users');

    return result
        .map((user) => User.fromMap(user))
        .toList();
  }

  Future<User?> findById(int id) async {
    final db = await sqfliteDB.database;

    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return User.fromMap(result.first);
  }

  Future<User?> findByEmail(String email) async {
    final db = await sqfliteDB.database;

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return User.fromMap(result.first);
  }

  Future<User?> login(
    String email,
    String password,
  ) async {
    final db = await sqfliteDB.database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return User.fromMap(result.first);
  }

  Future<int> update(User user) async {
    final db = await sqfliteDB.database;

    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await sqfliteDB.database;

    await db.delete(
      'subscriptions',
      where: 'user_id = ?',
      whereArgs: [id],
    );

    return db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
