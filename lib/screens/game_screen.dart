import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../services/database_service.dart';
import '../services/leaderboard_service.dart';
import '../services/puzzle_generator.dart';
import '../services/settings_service.dart';
import '../widgets/credits_bar.dart';
import '../widgets/number_pad.dart';
import '../widgets/sudoku_grid.dart';

class _Move {
  final int index;
  final int prevValue;
  final Set<int> prevNotes;
  _Move(this.index, this.prevValue, this.prevNotes);
}

class GameScreen extends StatefulWidget {
  final int level;
  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  Puzzle? _puzzle;
  late List<int> _board;
  late List<int> _given;
  late List<Set<int>> _notes;
  Set<int> _conflicts = {};
  int? _selected;
  bool _notesMode = false;
  int _mistakes = 0;
  int _seconds = 0;
  Timer? _timer;
  final List<_Move> _history = [];
  bool _solved = false;
  bool _gaveUp = false;
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await Future(() => PuzzleGenerator.generate(widget.level));
    if (!mounted) return;
    setState(() {
      _puzzle = p;
      _board = List<int>.from(p.clues);
      _given = List<int>.generate(p.size * p.size, (i) => p.clues[i] != 0 ? 1 : 0);
      _notes = List.generate(p.size * p.size, (_) => <int>{});
    });
    await SettingsService.instance.setLastUnfinishedLevel(widget.level);
    await SettingsService.instance.setHighestSeenLevel(widget.level);
    await SettingsService.instance.pushRecentLevel(widget.level);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _solved || _gameOver) return;
      setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _select(int i) {
    setState(() => _selected = i);
  }

  void _onNumber(int v) {
    if (_solved || _gameOver) return;
    final sel = _selected;
    if (sel == null) return;
    if (_given[sel] == 1) return;
    setState(() {
      if (_notesMode) {
        final prev = Set<int>.from(_notes[sel]);
        _history.add(_Move(sel, _board[sel], prev));
        if (_notes[sel].contains(v)) {
          _notes[sel].remove(v);
        } else {
          _notes[sel].add(v);
        }
      } else {
        _history.add(_Move(sel, _board[sel], Set<int>.from(_notes[sel])));
        if (_board[sel] == v) {
          _board[sel] = 0;
        } else {
          final isWrong = _puzzle!.solution[sel] != v;
          _board[sel] = v;
          _notes[sel].clear();
          if (isWrong) {
            _mistakes++;
            final limit = SettingsService.instance.mistakeLimit;
            if (limit > 0 && _mistakes >= limit) {
              _gameOver = true;
              _timer?.cancel();
            }
          }
        }
      }
      _recomputeConflicts();
      _checkSolved();
    });
  }

  void _onErase() {
    final sel = _selected;
    if (sel == null) return;
    if (_given[sel] == 1) return;
    setState(() {
      _history.add(_Move(sel, _board[sel], Set<int>.from(_notes[sel])));
      _board[sel] = 0;
      _notes[sel].clear();
      _recomputeConflicts();
    });
  }

  void _onUndo() {
    if (_history.isEmpty) return;
    setState(() {
      final m = _history.removeLast();
      _board[m.index] = m.prevValue;
      _notes[m.index] = m.prevNotes;
      _recomputeConflicts();
    });
  }

  void _recomputeConflicts() {
    final p = _puzzle!;
    final conflicts = <int>{};
    for (int i = 0; i < p.size * p.size; i++) {
      final v = _board[i];
      if (v == 0) continue;
      final r = i ~/ p.size, c = i % p.size;
      for (int j = 0; j < p.size; j++) {
        if (j != c && _board[r * p.size + j] == v) {
          conflicts.add(i);
        }
        if (j != r && _board[j * p.size + c] == v) {
          conflicts.add(i);
        }
      }
      final br = (r ~/ p.boxRows) * p.boxRows;
      final bc = (c ~/ p.boxCols) * p.boxCols;
      for (int dr = 0; dr < p.boxRows; dr++) {
        for (int dc = 0; dc < p.boxCols; dc++) {
          final j = (br + dr) * p.size + (bc + dc);
          if (j != i && _board[j] == v) conflicts.add(i);
        }
      }
    }
    _conflicts = conflicts;
  }

  void _checkSolved() {
    final p = _puzzle!;
    for (int i = 0; i < p.size * p.size; i++) {
      if (_board[i] != p.solution[i]) return;
    }
    _solved = true;
    _timer?.cancel();
    _onSolved();
  }

  Future<void> _onSolved() async {
    final strings = Strings(SettingsService.instance.lang);
    await SettingsService.instance.setLastUnfinishedLevel(null);

    bool newBest = false;
    if (!_gaveUp) {
      newBest = await DatabaseService.instance.recordScore(widget.level, _seconds);
      await SettingsService.instance.markSolved(widget.level);
      LeaderboardService.instance.postScore(
        level: widget.level,
        timeSeconds: _seconds,
        playerName: SettingsService.instance.playerName,
        deviceId: SettingsService.instance.deviceId,
      );
    }

    if (!mounted) return;
    _showSolvedSheet(strings, newBest);
  }

  Future<void> _showSolvedSheet(Strings strings, bool newBest) async {
    final theme = Theme.of(context);
    final entriesFuture = LeaderboardService.instance.getTop(widget.level);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (ctx, controller) {
            return SingleChildScrollView(
              controller: controller,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Icon(
                      _gaveUp ? Icons.flag_outlined : Icons.celebration,
                      color: theme.colorScheme.primary,
                      size: 56,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      _gaveUp ? strings.reveal : strings.solved,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      '${strings.level} ${widget.level}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!_gaveUp)
                    Center(
                      child: Text(
                        '${strings.yourTime}: ${_fmt(_seconds)}'
                            '${newBest ? '  ·  ${strings.newBest}' : ''}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: newBest ? theme.colorScheme.primary : null,
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(strings.leaderboard,
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  FutureBuilder<List<LeaderboardEntry>>(
                    future: entriesFuture,
                    builder: (ctx, snap) {
                      if (snap.connectionState != ConnectionState.done) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final entries = snap.data ?? const <LeaderboardEntry>[];
                      if (entries.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            '${strings.offline}\n${strings.noLeaderboard}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        );
                      }
                      return Column(
                        children: [
                          for (int i = 0; i < entries.length; i++)
                            ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                child: Text('${i + 1}'),
                              ),
                              title: Text(entries[i].playerName),
                              trailing: Text(_fmt(entries[i].timeSeconds)),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.home),
                          label: Text(strings.back),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) =>
                                    GameScreen(level: widget.level + 1),
                              ),
                            );
                          },
                          icon: const Icon(Icons.skip_next),
                          label: Text(strings.next),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _fmt(int s) {
    final mm = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  Future<void> _giveUp() async {
    final strings = Strings(SettingsService.instance.lang);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.giveUp),
        content: Text(strings.giveUpConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.reveal),
          ),
        ],
      ),
    );
    if (yes != true) return;
    setState(() {
      _gaveUp = true;
      _board = List<int>.from(_puzzle!.solution);
      _solved = true;
      _conflicts.clear();
    });
    _timer?.cancel();
    _onSolved();
  }

  Map<int, int> _remainingCounts() {
    final size = _puzzle!.size;
    final used = <int, int>{};
    for (final v in _board) {
      if (v == 0) continue;
      used[v] = (used[v] ?? 0) + 1;
    }
    return {for (int v = 1; v <= size; v++) v: size - (used[v] ?? 0)};
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings(SettingsService.instance.lang);
    final theme = Theme.of(context);

    if (_puzzle == null) {
      return Scaffold(
        appBar: AppBar(title: Text('${strings.level} ${widget.level}')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(strings.loadingBoard),
            ],
          ),
        ),
      );
    }

    final p = _puzzle!;
    final autoCheck = SettingsService.instance.autoCheck;
    final limit = SettingsService.instance.mistakeLimit;
    final mistakesText = limit > 0 ? '$_mistakes / $limit' : '$_mistakes';

    return Scaffold(
      appBar: AppBar(
        title: Text('${strings.level} ${widget.level} · ${p.size}×${p.size}'),
        actions: [
          IconButton(
            tooltip: strings.giveUp,
            icon: const Icon(Icons.flag_outlined),
            onPressed: _solved || _gameOver ? null : _giveUp,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Stat(icon: Icons.timer_outlined, label: strings.time, value: _fmt(_seconds)),
                  _Stat(
                      icon: Icons.error_outline,
                      label: strings.mistakes,
                      value: mistakesText,
                      danger: limit > 0 && _mistakes >= limit),
                  _Stat(
                      icon: Icons.dashboard_outlined,
                      label: strings.clueCount,
                      value: '${p.clueCount}'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: AspectRatio(
                aspectRatio: 1,
                child: SudokuGrid(
                  size: p.size,
                  boxRows: p.boxRows,
                  boxCols: p.boxCols,
                  board: _board,
                  givenMask: _given,
                  notes: _notes,
                  conflicts: _conflicts,
                  selected: _selected,
                  onSelect: _select,
                  autoCheck: autoCheck,
                  solution: p.solution,
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_gameOver)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.heart_broken,
                            color: theme.colorScheme.onErrorContainer),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            strings.gameOver,
                            style: TextStyle(
                                color: theme.colorScheme.onErrorContainer,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => GameScreen(level: widget.level),
                              ),
                            );
                          },
                          child: Text(strings.tryAgain),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: NumberPad(
                  size: p.size,
                  onNumber: _onNumber,
                  onErase: _onErase,
                  onUndo: _onUndo,
                  onToggleNotes: () => setState(() => _notesMode = !_notesMode),
                  notesMode: _notesMode,
                  eraseLabel: strings.erase,
                  notesLabel: strings.notes,
                  undoLabel: strings.undo,
                  remainingCounts: _remainingCounts(),
                ),
              ),
            ),
            const CreditsBar(onGradient: false),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool danger;
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = danger ? colors.error : colors.onSurface;
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant)),
            Text(value,
                style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ],
    );
  }
}
