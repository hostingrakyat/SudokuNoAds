import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../services/puzzle_generator.dart';
import '../services/settings_service.dart';
import '../widgets/app_background.dart';
import '../widgets/credits_bar.dart';
import 'custom_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _savedLevel;
  int _nextNewLevel = 1;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    final s = SettingsService.instance;
    setState(() {
      _savedLevel = s.lastUnfinishedLevel;
      _nextNewLevel = s.highestSolvedLevel + 1;
    });
  }

  Future<void> _play(int level) async {
    await SettingsService.instance.setLastLevel(level);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GameScreen(level: level)),
    );
    _refresh();
  }

  String _sizeLabel(int level) {
    final s = PuzzleGenerator.gridSizeForLevel(level);
    return '$s×$s';
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings(SettingsService.instance.lang);
    final hasSaved = _savedLevel != null;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
                if (mounted) _refresh();
              },
            ),
          ],
        ),
        extendBodyBehindAppBar: true,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.24)),
                          ),
                          child: const Icon(Icons.grid_on,
                              color: Colors.white, size: 44),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        strings.appTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.tagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      _ActionCard(
                        icon: Icons.play_arrow_rounded,
                        title: strings.newGame,
                        subtitle:
                            '${strings.newGameSub}\n${strings.level} $_nextNewLevel · ${_sizeLabel(_nextNewLevel)}',
                        onTap: () => _play(_nextNewLevel),
                      ),
                      const SizedBox(height: 14),
                      _ActionCard(
                        icon: Icons.history_rounded,
                        title: strings.continueGame,
                        subtitle: hasSaved
                            ? '${strings.continueSub}\n${strings.level} $_savedLevel · ${_sizeLabel(_savedLevel!)}'
                            : strings.noSaved,
                        onTap: hasSaved ? () => _play(_savedLevel!) : null,
                      ),
                      const SizedBox(height: 14),
                      _ActionCard(
                        icon: Icons.tune_rounded,
                        title: strings.custom,
                        subtitle: strings.customSub,
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const CustomScreen()),
                          );
                          if (mounted) _refresh();
                        },
                      ),
                      const Spacer(flex: 2),
                    ],
                  ),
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

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Opacity(
      opacity: disabled ? 0.55 : 1,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppBackground.accentBlue.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon,
                      color: AppBackground.accentBlue, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppBackground.accentBlue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppBackground.accentBlue.withOpacity(0.75),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: AppBackground.accentBlue.withOpacity(0.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
