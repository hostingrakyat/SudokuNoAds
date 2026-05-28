import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CreditsBar extends StatelessWidget {
  const CreditsBar({super.key});

  static const _tiktok = 'https://www.tiktok.com/@ir.riovansroring';
  static const _instagram = 'https://www.instagram.com/ir.riovansroring/';
  static const _youtube = 'https://youtube.com/@ir.riovanroring';

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // graceful: ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Created by: Ir. Riovan Styx Roring',
                style: TextStyle(
                  fontSize: 11,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              tooltip: 'TikTok',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              iconSize: 18,
              onPressed: () => _open(_tiktok),
              icon: const Icon(Icons.music_note),
            ),
            IconButton(
              tooltip: 'Instagram',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              iconSize: 18,
              onPressed: () => _open(_instagram),
              icon: const Icon(Icons.camera_alt),
            ),
            IconButton(
              tooltip: 'YouTube',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              iconSize: 18,
              onPressed: () => _open(_youtube),
              icon: const Icon(Icons.play_circle_fill),
            ),
          ],
        ),
      ),
    );
  }
}
