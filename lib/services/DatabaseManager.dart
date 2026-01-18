import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../modele/Redacteur.dart';

class DatabaseManager {
  Future<Database> initialisation() async {
    String path = await getDatabasesPath();
    return await openDatabase(
      join(path, 'magazine_database.db'),
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          '''
          CREATE TABLE redacteurs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            prenom TEXT,
            email TEXT
          )
          ''',
        );
      },
    );
  }

  Future<void> insererRedacteur(Redacteur redacteur) async {
    final db = await initialisation();
    await db.insert(
      'redacteurs',
      redacteur.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Redacteur>> recupererRedacteurs() async {
    final db = await initialisation();
    final List<Map<String, dynamic>> maps = await db.query('redacteurs');
    return List.generate(maps.length, (i) {
      return Redacteur.fromMap(maps[i]);
    });
  }

  Future<void> updateRedacteur(Redacteur redacteur) async {
    final db = await initialisation();
    await db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

  Future<void> supprimerRedacteur(int id) async {
    final db = await initialisation();
    await db.delete(
      'redacteurs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
