import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';

import '../models/crypto_model.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> initDB() async {
    if (_db != null) return _db!;
    String path = join(await getDatabasesPath(), 'crypto.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cryptos (
            id TEXT PRIMARY KEY,
            name TEXT,
            symbol TEXT,
            priceUsd REAL
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<void> insertCrypto(Crypto crypto) async {
    final db = await initDB();
    await db.insert(
      'cryptos',
      crypto.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Crypto>> getCryptos() async {
    final db = await initDB();
    final List<Map<String, dynamic>> maps = await db.query('cryptos');
    return List.generate(maps.length, (i) {
      return Crypto(
        id: maps[i]['id'],
        name: maps[i]['name'],
        symbol: maps[i]['symbol'],
        priceUsd: maps[i]['priceUsd'],
      );
    });
  }

  static Future<void> clearCryptos() async {
    final db = await initDB();
    await db.delete('cryptos');
  }
}
