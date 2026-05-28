import 'dart:math';

class Puzzle {
  final int level;
  final int size;
  final int boxRows;
  final int boxCols;
  final List<int> solution;
  final List<int> clues;
  final int clueCount;

  Puzzle({
    required this.level,
    required this.size,
    required this.boxRows,
    required this.boxCols,
    required this.solution,
    required this.clues,
    required this.clueCount,
  });

  int idx(int r, int c) => r * size + c;
}

class PuzzleGenerator {
  static int gridSizeForLevel(int level) {
    if (level < 50) return 4;
    if (level < 500) return 9;
    return 16;
  }

  static int targetClueCount(int level, int size) {
    final base = 58 - (level ~/ 10);
    final clamped = base < 17 ? 17 : base;
    if (size == 4) {
      final maxClues = 12;
      final minClues = 4;
      final scaled = (clamped * (maxClues / 58)).round();
      return scaled.clamp(minClues, maxClues);
    }
    if (size == 16) {
      final scaled = (clamped * (180.0 / 58)).round();
      return scaled.clamp(80, 200);
    }
    return clamped;
  }

  static (int, int) boxDimsForSize(int size) {
    switch (size) {
      case 4:
        return (2, 2);
      case 9:
        return (3, 3);
      case 16:
        return (4, 4);
      default:
        throw ArgumentError('unsupported grid size $size');
    }
  }

  static Puzzle generate(int level) {
    final size = gridSizeForLevel(level);
    final (boxRows, boxCols) = boxDimsForSize(size);
    final rng = Random(level == 0 ? 1 : level);

    final solution = _buildSolution(size, boxRows, boxCols, rng);
    final clues = List<int>.from(solution);

    final targetClues = targetClueCount(level, size);
    final cellsToRemove = size * size - targetClues;

    final indices = List<int>.generate(size * size, (i) => i);
    _shuffle(indices, rng);
    int removed = 0;
    for (final i in indices) {
      if (removed >= cellsToRemove) break;
      clues[i] = 0;
      removed++;
    }

    return Puzzle(
      level: level,
      size: size,
      boxRows: boxRows,
      boxCols: boxCols,
      solution: solution,
      clues: clues,
      clueCount: targetClues,
    );
  }

  static List<int> _buildSolution(int size, int boxRows, int boxCols, Random rng) {
    final base = List<int>.generate(size, (i) => i + 1);
    _shuffle(base, rng);

    final rowOrder = <int>[];
    final bands = List<int>.generate(boxCols, (i) => i);
    _shuffle(bands, rng);
    for (final band in bands) {
      final rowsInBand = List<int>.generate(boxRows, (i) => band * boxRows + i);
      _shuffle(rowsInBand, rng);
      rowOrder.addAll(rowsInBand);
    }

    final colOrder = <int>[];
    final stacks = List<int>.generate(boxRows, (i) => i);
    _shuffle(stacks, rng);
    for (final stack in stacks) {
      final colsInStack = List<int>.generate(boxCols, (i) => stack * boxCols + i);
      _shuffle(colsInStack, rng);
      colOrder.addAll(colsInStack);
    }

    final grid = List<int>.filled(size * size, 0);
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final patternIndex = _patternIndex(r, c, boxRows, boxCols, size);
        grid[r * size + c] = base[patternIndex];
      }
    }

    final shuffled = List<int>.filled(size * size, 0);
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        shuffled[r * size + c] = grid[rowOrder[r] * size + colOrder[c]];
      }
    }
    return shuffled;
  }

  static int _patternIndex(int r, int c, int boxRows, int boxCols, int size) {
    // Standard latin-square baseline for square sub-boxes (boxRows == boxCols).
    // pattern(r, c) = (n * (r % n) + r // n + c) mod n^2  where n = boxRows.
    return (boxRows * (r % boxRows) + (r ~/ boxRows) + c) % size;
  }

  static void _shuffle<T>(List<T> list, Random rng) {
    for (int i = list.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }
}
