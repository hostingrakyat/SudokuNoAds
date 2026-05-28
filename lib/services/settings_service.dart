import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/strings.dart';

class SettingsService {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  late SharedPreferences _prefs;
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    _prefs = await SharedPreferences.getInstance();
    _ready = true;
  }

  static const _kLang = 'lang';
  static const _kPlayerName = 'player_name';
  static const _kAutoCheck = 'auto_check';
  static const _kMistakeLimit = 'mistake_limit';
  static const _kLastLevel = 'last_level';
  static const _kLastUnfinished = 'last_unfinished_level';
  static const _kHighestSeen = 'highest_seen_level';
  static const _kHighestSolved = 'highest_solved_level';
  static const _kRecent = 'recent_levels';

  AppLang get lang {
    final s = _prefs.getString(_kLang);
    return s == 'id' ? AppLang.id : AppLang.en;
  }

  Future<void> setLang(AppLang l) => _prefs.setString(_kLang, l == AppLang.id ? 'id' : 'en');

  bool get hasLang => _prefs.containsKey(_kLang);

  String get playerName => _prefs.getString(_kPlayerName) ?? 'Player';
  Future<void> setPlayerName(String name) => _prefs.setString(_kPlayerName, name);

  bool get autoCheck => _prefs.getBool(_kAutoCheck) ?? false;
  Future<void> setAutoCheck(bool v) => _prefs.setBool(_kAutoCheck, v);

  /// 0 = no limit
  int get mistakeLimit => _prefs.getInt(_kMistakeLimit) ?? 0;
  Future<void> setMistakeLimit(int v) => _prefs.setInt(_kMistakeLimit, v);

  int get lastLevel => _prefs.getInt(_kLastLevel) ?? 1;
  Future<void> setLastLevel(int v) => _prefs.setInt(_kLastLevel, v);

  int? get lastUnfinishedLevel => _prefs.getInt(_kLastUnfinished);
  Future<void> setLastUnfinishedLevel(int? v) async {
    if (v == null) {
      await _prefs.remove(_kLastUnfinished);
    } else {
      await _prefs.setInt(_kLastUnfinished, v);
    }
  }

  int get highestSeenLevel => _prefs.getInt(_kHighestSeen) ?? 1;
  Future<void> setHighestSeenLevel(int v) async {
    if (v > highestSeenLevel) await _prefs.setInt(_kHighestSeen, v);
  }

  /// 0 means the player hasn't solved any level yet.
  int get highestSolvedLevel => _prefs.getInt(_kHighestSolved) ?? 0;
  Future<void> markSolved(int level) async {
    if (level > highestSolvedLevel) {
      await _prefs.setInt(_kHighestSolved, level);
    }
  }

  List<int> get recentLevels {
    final raw = _prefs.getStringList(_kRecent) ?? const [];
    return raw.map(int.tryParse).whereType<int>().toList();
  }

  Future<void> pushRecentLevel(int level) async {
    final list = recentLevels;
    list.removeWhere((e) => e == level);
    list.insert(0, level);
    while (list.length > 10) {
      list.removeLast();
    }
    await _prefs.setStringList(_kRecent, list.map((e) => e.toString()).toList());
  }

  String get deviceId {
    var id = _prefs.getString('device_id');
    if (id == null || id.isEmpty) {
      id = _generateDeviceId();
      _prefs.setString('device_id', id);
    }
    return id;
  }

  String _generateDeviceId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final rnd = (now * 2862933555777941757) ^ (now >> 7);
    return 'dev_${rnd.toRadixString(36)}';
  }
}
