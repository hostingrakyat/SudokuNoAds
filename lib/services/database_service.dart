import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class HighScore {
  final int level;
  final int bestSeconds;
  final DateTime achievedAt;
  HighScore({required this.level, required this.bestSeconds, required this.achievedAt});
}

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'sudoku_no_ads.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE high_scores (
            level INTEGER PRIMARY KEY,
            best_seconds INTEGER NOT NULL,
            achieved_at INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<HighScore?> getHighScore(int level) async {
    final db = await _database;
    final rows = await db.query('high_scores', where: 'level = ?', whereArgs: [level], limit: 1);
    if (rows.isEmpty) return null;
    final r = rows.first;
    return HighScore(
      level: r['level'] as int,
      bestSeconds: r['best_seconds'] as int,
      achievedAt: DateTime.fromMillisecondsSinceEpoch(r['achieved_at'] as int),
    );
  }

  /// Returns true if this is a new best.
  Future<bool> recordScore(int level, int seconds) async {
    final db = await _database;
    final existing = await getHighScore(level);
    if (existing != null && existing.bestSeconds <= seconds) {
      return false;
    }
    await db.insert(
      'high_scores',
      {
        'level': level,
        'best_seconds': seconds,
        'achieved_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return true;
  }

  Future<Map<int, int>> getBestTimesForLevels(List<int> levels) async {
    if (levels.isEmpty) return {};
    final db = await _database;
    final placeholders = List.filled(levels.length, '?').join(',');
    final rows = await db.rawQuery(
      'SELECT level, best_seconds FROM high_scores WHERE level IN ($placeholders)',
      levels,
    );
    return {for (final r in rows) r['level'] as int: r['best_seconds'] as int};
  }
}
