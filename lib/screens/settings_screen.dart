import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../services/settings_service.dart';
import '../widgets/credits_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late bool _autoCheck;
  late int _mistakeLimit;
  late AppLang _lang;

  static const _limits = [0, 3, 5, 10];

  @override
  void initState() {
    super.initState();
    final s = SettingsService.instance;
    _nameCtrl = TextEditingController(text: s.playerName);
    _autoCheck = s.autoCheck;
    _mistakeLimit = s.mistakeLimit;
    _lang = s.lang;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings(_lang);
    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: strings.playerName,
                      hintText: strings.inputName,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (s) => SettingsService.instance.setPlayerName(
                      s.trim().isEmpty ? 'Player' : s.trim(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: Text(strings.autoCheck),
                    value: _autoCheck,
                    onChanged: (v) {
                      setState(() => _autoCheck = v);
                      SettingsService.instance.setAutoCheck(v);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(strings.mistakeLimit,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final v in _limits)
                        ChoiceChip(
                          label: Text(v == 0 ? strings.noLimit : '$v'),
                          selected: _mistakeLimit == v,
                          onSelected: (_) {
                            setState(() => _mistakeLimit = v);
                            SettingsService.instance.setMistakeLimit(v);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(strings.pickLanguage,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('English'),
                        selected: _lang == AppLang.en,
                        onSelected: (_) {
                          setState(() => _lang = AppLang.en);
                          SettingsService.instance.setLang(AppLang.en);
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Bahasa Indonesia'),
                        selected: _lang == AppLang.id,
                        onSelected: (_) {
                          setState(() => _lang = AppLang.id);
                          SettingsService.instance.setLang(AppLang.id);
                        },
                      ),
                    ],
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
