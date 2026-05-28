import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

class LeaderboardEntry {
  final String playerName;
  final int timeSeconds;
  final DateTime? at;
  LeaderboardEntry({required this.playerName, required this.timeSeconds, this.at});
}

class LeaderboardService {
  LeaderboardService._();
  static final LeaderboardService instance = LeaderboardService._();

  static const _baseUrl = 'https://bisdig.xyz/api/sudokunoads';
  static const _timeout = Duration(seconds: 4);

  Future<bool> _isOnline() async {
    try {
      final result = await Connectivity().checkConnectivity();
      if (result.contains(ConnectivityResult.none)) return false;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> postScore({
    required int level,
    required int timeSeconds,
    required String playerName,
    required String deviceId,
  }) async {
    if (!await _isOnline()) return;
    try {
      await http
          .post(
            Uri.parse('$_baseUrl/score'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'level': level,
              'time_seconds': timeSeconds,
              'player_name': playerName,
              'device_id': deviceId,
            }),
          )
          .timeout(_timeout);
    } catch (_) {
      // graceful: silently ignore network failures
    }
  }

  Future<List<LeaderboardEntry>> getTop(int level, {int limit = 10}) async {
    if (!await _isOnline()) return const [];
    try {
      final resp = await http
          .get(Uri.parse('$_baseUrl/top?level=$level&limit=$limit'))
          .timeout(_timeout);
      if (resp.statusCode != 200) return const [];
      final data = jsonDecode(resp.body);
      if (data is! List) return const [];
      return data.map((e) {
        final m = e as Map<String, dynamic>;
        return LeaderboardEntry(
          playerName: (m['player_name'] ?? 'Player').toString(),
          timeSeconds: (m['time_seconds'] as num?)?.toInt() ?? 0,
          at: m['at'] != null ? DateTime.tryParse(m['at'].toString()) : null,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }
}
