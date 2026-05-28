import 'package:flutter/material.dart';

class NumberPad extends StatelessWidget {
  final int size;
  final ValueChanged<int> onNumber;
  final VoidCallback onErase;
  final VoidCallback onUndo;
  final VoidCallback onToggleNotes;
  final bool notesMode;
  final String eraseLabel;
  final String notesLabel;
  final String undoLabel;
  final Map<int, int> remainingCounts;

  const NumberPad({
    super.key,
    required this.size,
    required this.onNumber,
    required this.onErase,
    required this.onUndo,
    required this.onToggleNotes,
    required this.notesMode,
    required this.eraseLabel,
    required this.notesLabel,
    required this.undoLabel,
    required this.remainingCounts,
  });

  String _label(int v) {
    if (v <= 9) return '$v';
    return String.fromCharCode('A'.codeUnitAt(0) + (v - 10));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final perRow = size == 16 ? 8 : (size == 9 ? 9 : 4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ActionBtn(
              icon: Icons.undo,
              label: undoLabel,
              onTap: onUndo,
            ),
            _ActionBtn(
              icon: notesMode ? Icons.edit_note : Icons.edit_outlined,
              label: notesLabel,
              highlighted: notesMode,
              onTap: onToggleNotes,
            ),
            _ActionBtn(
              icon: Icons.backspace_outlined,
              label: eraseLabel,
              onTap: onErase,
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (int row = 0; row < (size / perRow).ceil(); row++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: List.generate(perRow, (col) {
                final v = row * perRow + col + 1;
                if (v > size) {
                  return const Expanded(child: SizedBox.shrink());
                }
                final remaining = remainingCounts[v] ?? 0;
                final done = remaining <= 0;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Material(
                      color: done
                          ? colors.surfaceContainerHighest
                          : colors.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: done ? null : () => onNumber(v),
                        child: Container(
                          height: size == 16 ? 36 : 44,
                          alignment: Alignment.center,
                          child: Text(
                            _label(v),
                            style: TextStyle(
                              fontSize: size == 16 ? 16 : 20,
                              fontWeight: FontWeight.bold,
                              color: done
                                  ? colors.onSurfaceVariant
                                  : colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;
  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: highlighted ? colors.primary : colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 18,
                  color: highlighted ? colors.onPrimary : colors.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: highlighted ? colors.onPrimary : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
