import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../services/database_service.dart';
import '../services/puzzle_generator.dart';
import '../services/settings_service.dart';
import '../widgets/app_background.dart';
import '../widgets/credits_bar.dart';
import 'game_screen.dart';

class CustomScreen extends StatefulWidget {
  const CustomScreen({super.key});

  @override
  State<CustomScreen> createState() => _CustomScreenState();
}

class _CustomScreenState extends State<CustomScreen> {
  late TextEditingController _ctrl;
  int _level = 1;
  Map<int, int> _bestTimes = {};
  List<int> _recent = const [];

  @override
  void initState() {
    super.initState();
    _level = SettingsService.instance.lastLevel.clamp(1, 999999999);
    _ctrl = TextEditingController(text: '$_level');
    _recent = SettingsService.instance.recentLevels;
    _loadBest();
  }

  Future<void> _loadBest() async {
    if (_recent.isEmpty) return;
    final times = await DatabaseService.instance.getBestTimesForLevels(_recent);
    if (!mounted) return;
    setState(() => _bestTimes = times);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _setLevel(int v) {
    final clamped = v < 1 ? 1 : v;
    setState(() {
      _level = clamped;
      _ctrl.text = '$clamped';
      _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
    });
  }

  Future<void> _play(int level) async {
    await SettingsService.instance.setLastLevel(level);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GameScreen(level: level)),
    );
    if (!mounted) return;
    setState(() {
      _recent = SettingsService.instance.recentLevels;
    });
    _loadBest();
  }

  String _sizeLabel(int level) {
    final s = PuzzleGenerator.gridSizeForLevel(level);
    return '$s×$s';
  }

  String _difficultyLabel(int level, Strings strings) {
    if (level < 50) return strings.beginner;
    if (level < 500) return strings.standard;
    return strings.expert;
  }

  String _fmt(int s) {
    final mm = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings(SettingsService.instance.lang);
    final size = PuzzleGenerator.gridSizeForLevel(_level);
    final clues = PuzzleGenerator.targetClueCount(_level, size);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(strings.custom,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding:
                      const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  children: [
                    _GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CardTitle(strings.jumpTo),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _RoundIconBtn(
                                icon: Icons.remove,
                                onTap: () => _setLevel(_level - 1),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _ctrl,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  onChanged: (s) {
                                    final v = int.tryParse(s) ?? 1;
                                    _level = v < 1 ? 1 : v;
                                  },
                                  onSubmitted: (s) =>
                                      _setLevel(int.tryParse(s) ?? 1),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppBackground.accentBlue,
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets
                                        .symmetric(vertical: 14),
                                    border: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _RoundIconBtn(
                                icon: Icons.add,
                                onTap: () => _setLevel(_level + 1),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final p in const [1, 10, 50, 100, 500, 1000])
                                _QuickChip(
                                  label: '$p',
                                  onTap: () => _setLevel(p),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _PreviewBadge(
                                  label: strings.size,
                                  value: _sizeLabel(_level)),
                              const SizedBox(width: 8),
                              _PreviewBadge(
                                  label: strings.clueCount,
                                  value: '$clues'),
                              const SizedBox(width: 8),
                              _PreviewBadge(
                                  label: strings.difficulty,
                                  value: _difficultyLabel(_level, strings)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _WhitePillButton(
                            icon: Icons.play_arrow_rounded,
                            label: strings.start,
                            primary: true,
                            onTap: () => _play(_level),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _WhitePillButton(
                            icon: Icons.casino_rounded,
                            label: strings.randomLevel,
                            primary: false,
                            onTap: () {
                              final highest = SettingsService
                                  .instance.highestSeenLevel;
                              final upper = max(50, highest + 50);
                              final r = Random().nextInt(upper) + 1;
                              _setLevel(r);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CardTitle(strings.recent),
                          const SizedBox(height: 6),
                          if (_recent.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8),
                              child: Text(strings.noRecent,
                                  style: TextStyle(
                                      color:
                                          Colors.white.withOpacity(0.8))),
                            )
                          else
                            ..._recent.map((lv) {
                              final best = _bestTimes[lv];
                              return _RecentTile(
                                level: lv,
                                size: _sizeLabel(lv),
                                bestTime: best == null
                                    ? strings.noBest
                                    : '${strings.bestTimes}: ${_fmt(best)}',
                                onTap: () => _play(lv),
                              );
                            }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const CreditsBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: child,
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String text;
  const _CardTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 16,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _RoundIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.20),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.18),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewBadge extends StatelessWidget {
  final String label;
  final String value;
  const _PreviewBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.18)),
        ),
        child: Column(
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                )),
          ],
        ),
      ),
    );
  }
}

class _WhitePillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;
  const _WhitePillButton({
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = primary ? Colors.white : Colors.white.withOpacity(0.18);
    final fg = primary ? AppBackground.accentBlue : Colors.white;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: primary
                ? null
                : Border.all(color: Colors.white.withOpacity(0.25)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  final int level;
  final String size;
  final String bestTime;
  final VoidCallback onTap;
  const _RecentTile({
    required this.level,
    required this.size,
    required this.bestTime,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$level',
                    style: const TextStyle(
                      color: AppBackground.accentBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Level $level · $size',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                      Text(bestTime,
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.78),
                              fontSize: 12)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: Colors.white.withOpacity(0.8)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
