import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';
import '../widgets/credits_bar.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _levelCtrl;
  int _level = 1;
  Map<int, int> _bestTimes = {};
  List<int> _recent = const [];
  int? _continueLevel;

  @override
  void initState() {
    super.initState();
    final s = SettingsService.instance;
    _level = s.lastLevel.clamp(1, 9999999);
    _levelCtrl = TextEditingController(text: '$_level');
    _continueLevel = s.lastUnfinishedLevel;
    _recent = s.recentLevels;
    _refreshBestTimes();
  }

  Future<void> _refreshBestTimes() async {
    final s = SettingsService.instance;
    _recent = s.recentLevels;
    _continueLevel = s.lastUnfinishedLevel;
    final times = await DatabaseService.instance.getBestTimesForLevels(_recent);
    if (!mounted) return;
    setState(() {
      _bestTimes = times;
    });
  }

  @override
  void dispose() {
    _levelCtrl.dispose();
    super.dispose();
  }

  void _setLevel(int v) {
    final clamped = v < 1 ? 1 : v;
    setState(() {
      _level = clamped;
      _levelCtrl.text = '$clamped';
      _levelCtrl.selection = TextSelection.collapsed(offset: _levelCtrl.text.length);
    });
  }

  Future<void> _playLevel(int level) async {
    await SettingsService.instance.setLastLevel(level);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GameScreen(level: level)),
    );
    await _refreshBestTimes();
  }

  String _formatSeconds(int s) {
    final mm = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  String _sizeLabel(int level) {
    if (level < 50) return '4×4';
    if (level < 500) return '9×9';
    return '16×16';
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings(SettingsService.instance.lang);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_continueLevel != null) ...[
                    Card(
                      color: theme.colorScheme.primaryContainer,
                      child: ListTile(
                        leading: Icon(Icons.play_circle_fill,
                            color: theme.colorScheme.onPrimaryContainer),
                        title: Text('${strings.continueBtn} · ${strings.level} $_continueLevel',
                            style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
                        subtitle: Text(_sizeLabel(_continueLevel!),
                            style: TextStyle(color: theme.colorScheme.onPrimaryContainer)),
                        trailing: Icon(Icons.chevron_right,
                            color: theme.colorScheme.onPrimaryContainer),
                        onTap: () => _playLevel(_continueLevel!),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(strings.jumpTo, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              IconButton.filledTonal(
                                onPressed: () => _setLevel(_level - 1),
                                icon: const Icon(Icons.remove),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _levelCtrl,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  onChanged: (s) {
                                    final v = int.tryParse(s) ?? 1;
                                    _level = v < 1 ? 1 : v;
                                  },
                                  onSubmitted: (s) {
                                    final v = int.tryParse(s) ?? 1;
                                    _setLevel(v);
                                  },
                                  decoration: InputDecoration(
                                    labelText: strings.levelPicker,
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                onPressed: () => _setLevel(_level + 1),
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final p in const [10, 50, 100, 500, 1000])
                                ActionChip(
                                  label: Text('$p'),
                                  onPressed: () => _setLevel(p),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () => _playLevel(_level),
                                  icon: const Icon(Icons.play_arrow),
                                  label: Text('${strings.start} · ${_sizeLabel(_level)}'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.tonalIcon(
                                onPressed: () {
                                  final highest = SettingsService.instance.highestSeenLevel;
                                  final upper = max(50, highest + 50);
                                  final r = Random().nextInt(upper) + 1;
                                  _setLevel(r);
                                  _playLevel(r);
                                },
                                icon: const Icon(Icons.casino),
                                label: Text(strings.randomLevel),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(strings.recent, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          if (_recent.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(strings.noRecent,
                                  style: theme.textTheme.bodyMedium),
                            )
                          else
                            ..._recent.map((lv) {
                              final best = _bestTimes[lv];
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor: theme.colorScheme.secondaryContainer,
                                  child: Text('$lv',
                                      style: TextStyle(
                                          color: theme.colorScheme.onSecondaryContainer,
                                          fontSize: 12)),
                                ),
                                title: Text('${strings.level} $lv · ${_sizeLabel(lv)}'),
                                subtitle: best == null
                                    ? Text(strings.noBest)
                                    : Text('${strings.bestTimes}: ${_formatSeconds(best)}'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _playLevel(lv),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const CreditsBar(),
          ],
        ),
      ),
    );
  }
}
