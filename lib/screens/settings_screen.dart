import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../services/settings_service.dart';
import '../widgets/app_background.dart';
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
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(strings.settings,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  children: [
                    _Section(
                      title: strings.playerName,
                      child: TextField(
                        controller: _nameCtrl,
                        style: const TextStyle(
                            color: AppBackground.accentBlue,
                            fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          hintText: strings.inputName,
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (s) => SettingsService.instance
                            .setPlayerName(
                                s.trim().isEmpty ? 'Player' : s.trim()),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _Section(
                      title: strings.autoCheck,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        tileColor: Colors.transparent,
                        activeColor: Colors.white,
                        activeTrackColor:
                            Colors.white.withOpacity(0.5),
                        title: Text(strings.autoCheck,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                        value: _autoCheck,
                        onChanged: (v) {
                          setState(() => _autoCheck = v);
                          SettingsService.instance.setAutoCheck(v);
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    _Section(
                      title: strings.mistakeLimit,
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final v in _limits)
                            _ChoicePill(
                              label: v == 0 ? strings.noLimit : '$v',
                              selected: _mistakeLimit == v,
                              onTap: () {
                                setState(() => _mistakeLimit = v);
                                SettingsService.instance
                                    .setMistakeLimit(v);
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _Section(
                      title: strings.language,
                      child: Row(
                        children: [
                          Expanded(
                            child: _ChoicePill(
                              label: '🇺🇸  English',
                              selected: _lang == AppLang.en,
                              onTap: () {
                                setState(() => _lang = AppLang.en);
                                SettingsService.instance
                                    .setLang(AppLang.en);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ChoicePill(
                              label: '🇮🇩  Indonesia',
                              selected: _lang == AppLang.id,
                              onTap: () {
                                setState(() => _lang = AppLang.id);
                                SettingsService.instance
                                    .setLang(AppLang.id);
                              },
                            ),
                          ),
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

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.2,
              )),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.white : Colors.white.withOpacity(0.10),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? Colors.transparent
                  : Colors.white.withOpacity(0.22),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color:
                    selected ? AppBackground.accentBlue : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
