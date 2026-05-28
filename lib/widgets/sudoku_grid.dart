import 'package:flutter/material.dart';

class SudokuGrid extends StatelessWidget {
  final int size;
  final int boxRows;
  final int boxCols;
  final List<int> board;
  final List<int> givenMask;
  final List<Set<int>> notes;
  final Set<int> conflicts;
  final int? selected;
  final ValueChanged<int> onSelect;
  final bool autoCheck;
  final List<int> solution;

  const SudokuGrid({
    super.key,
    required this.size,
    required this.boxRows,
    required this.boxCols,
    required this.board,
    required this.givenMask,
    required this.notes,
    required this.conflicts,
    required this.selected,
    required this.onSelect,
    required this.autoCheck,
    required this.solution,
  });

  bool _isPeer(int a, int b) {
    if (a == b) return false;
    final ra = a ~/ size, ca = a % size;
    final rb = b ~/ size, cb = b % size;
    if (ra == rb || ca == cb) return true;
    return (ra ~/ boxRows) == (rb ~/ boxRows) &&
        (ca ~/ boxCols) == (cb ~/ boxCols);
  }

  String _label(int v) {
    if (v <= 9) return '$v';
    return String.fromCharCode('A'.codeUnitAt(0) + (v - 10));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectedValue = (selected != null && board[selected!] != 0) ? board[selected!] : null;

    return LayoutBuilder(builder: (context, constraints) {
      final side = constraints.maxWidth.clamp(0.0, constraints.maxHeight);
      final cellSize = side / size;
      final fontSize = size == 4
          ? cellSize * 0.45
          : size == 9
              ? cellSize * 0.5
              : cellSize * 0.55;

      return SizedBox(
        width: side,
        height: side,
        child: Stack(
          children: [
            GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: size),
              itemCount: size * size,
              itemBuilder: (context, i) {
                final r = i ~/ size, c = i % size;
                final v = board[i];
                final given = givenMask[i] == 1;
                final isSelected = selected == i;
                final isPeer = selected != null && _isPeer(selected!, i);
                final sameValue = selectedValue != null && v == selectedValue;
                final hasConflict = conflicts.contains(i);
                final wrong = autoCheck && !given && v != 0 && solution[i] != v;

                Color bg = colors.surface;
                if (isSelected) {
                  bg = colors.primary.withOpacity(0.25);
                } else if (sameValue) {
                  bg = colors.primary.withOpacity(0.14);
                } else if (isPeer) {
                  bg = colors.primary.withOpacity(0.06);
                }

                final rightThick = ((c + 1) % boxCols == 0) && c != size - 1;
                final bottomThick = ((r + 1) % boxRows == 0) && r != size - 1;

                Color textColor;
                if (wrong || hasConflict) {
                  textColor = Colors.red.shade700;
                } else if (given) {
                  textColor = colors.onSurface;
                } else {
                  textColor = colors.primary;
                }

                return GestureDetector(
                  onTap: () => onSelect(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: bg,
                      border: Border(
                        right: BorderSide(
                          color: colors.outline,
                          width: rightThick ? 2.0 : 0.5,
                        ),
                        bottom: BorderSide(
                          color: colors.outline,
                          width: bottomThick ? 2.0 : 0.5,
                        ),
                        top: BorderSide(
                          color: colors.outline,
                          width: r == 0 ? 2.0 : 0.0,
                        ),
                        left: BorderSide(
                          color: colors.outline,
                          width: c == 0 ? 2.0 : 0.0,
                        ),
                      ),
                    ),
                    child: Center(
                      child: v == 0
                          ? _NotesView(
                              size: size,
                              notes: notes[i],
                              fontSize: fontSize * 0.32,
                              color: colors.onSurfaceVariant,
                              labelFn: _label,
                            )
                          : Text(
                              _label(v),
                              style: TextStyle(
                                fontSize: fontSize,
                                fontWeight: given ? FontWeight.bold : FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }
}

class _NotesView extends StatelessWidget {
  final int size;
  final Set<int> notes;
  final double fontSize;
  final Color color;
  final String Function(int) labelFn;
  const _NotesView({
    required this.size,
    required this.notes,
    required this.fontSize,
    required this.color,
    required this.labelFn,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    final cols = size == 16 ? 4 : (size == 9 ? 3 : 2);
    final rows = (size / cols).ceil();
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(rows, (r) {
          return Expanded(
            child: Row(
              children: List.generate(cols, (c) {
                final v = r * cols + c + 1;
                if (v > size) return const Expanded(child: SizedBox.shrink());
                return Expanded(
                  child: Center(
                    child: Text(
                      notes.contains(v) ? labelFn(v) : '',
                      style: TextStyle(fontSize: fontSize, color: color),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}
