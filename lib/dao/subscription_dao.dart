import '../database/sqflite_database.dart';
import '../models/subscription.dart';

class SubscriptionDao {
  final sqfliteDB = SqfliteDatabase.instance;

  Future<int> create(Subscription subscription) async {
    final db = await sqfliteDB.database;

    return db.insert('subscriptions', subscription.toMap());
  }

  Future<List<Subscription>> findAll() async {
    final db = await sqfliteDB.database;

    final result = await db.query('subscriptions', orderBy: 'name ASC');

    return result.map((item) => Subscription.fromMap(item)).toList();
  }

  Future<List<Subscription>> findByUser(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.query(
      'subscriptions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );

    return result.map((item) => Subscription.fromMap(item)).toList();
  }

  Future<Subscription?> findById(int id) async {
    final db = await sqfliteDB.database;

    final result = await db.query(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Subscription.fromMap(result.first);
  }

  Future<int> update(Subscription subscription) async {
    final db = await sqfliteDB.database;

    return db.update(
      'subscriptions',
      subscription.toMap(),
      where: 'id = ?',
      whereArgs: [subscription.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await sqfliteDB.database;

    return db.delete(
      'subscriptions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> cancel(int id) async {
    final db = await sqfliteDB.database;

    return db.update(
      'subscriptions',
      {
        'is_cancelled': 1,
        'cancelled_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> activate(int id) async {
    final db = await sqfliteDB.database;

    return db.update(
      'subscriptions',
      {
        'is_cancelled': 0,
        'cancelled_at': null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> pause(int id, DateTime pausedUntil) async {
    final db = await sqfliteDB.database;

    return db.update(
      'subscriptions',
      {
        'is_paused': 1,
        'paused_until':
            pausedUntil.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> resume(int id) async {
    final db = await sqfliteDB.database;

    return db.update(
      'subscriptions',
      {
        'is_paused': 0,
        'paused_until': null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> getMonthlyTotal(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.rawQuery("SELECT SUM(price) AS total FROM subscriptions WHERE user_id = ? AND is_cancelled = 0 AND is_paused = 0", [userId]);

    final total = result.first['total'];

    if (total == null) {
      return 0;
    }

    return (total as num).toDouble();
  }

  Future<int> countByUser(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.rawQuery("SELECT COUNT(*) AS total FROM subscriptions WHERE user_id = ?", [userId]);

    return result.first['total'] as int;
  }

  Future<int> countActiveByUser(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.rawQuery("SELECT COUNT(*) AS total FROM subscriptions WHERE user_id = ? AND is_cancelled = 0", [userId]);

    return result.first['total'] as int;
  }

  Future<int> countPausedByUser(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.rawQuery("SELECT COUNT(*) AS total FROM subscriptions WHERE user_id = ? AND is_paused = 1", [userId]);

    return result.first['total'] as int;
  }

  Future<int> countCancelledByUser(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.rawQuery("SELECT COUNT(*) AS total FROM subscriptions WHERE user_id = ? AND is_cancelled = 1", [userId]);

    return result.first['total'] as int;
  }

  Future<List<Subscription>> findActiveByUser(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.query(
      'subscriptions',
      where:
          'user_id = ? AND is_cancelled = 0',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );

    return result.map((item) => Subscription.fromMap(item)).toList();
  }

  Future<List<Subscription>> findPausedByUser(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.query(
      'subscriptions',
      where:
          'user_id = ? AND is_paused = 1',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );

    return result.map((item) => Subscription.fromMap(item)).toList();
  }

  Future<List<Subscription>> findCancelledByUser(int userId) async {
    final db = await sqfliteDB.database;

    final result = await db.query(
      'subscriptions',
      where:
          'user_id = ? AND is_cancelled = 1',
      whereArgs: [userId],
      orderBy: 'name ASC',
    );

    return result.map((item) => Subscription.fromMap(item)).toList();
  }
}
