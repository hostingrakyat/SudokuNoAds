import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CreditsBar extends StatelessWidget {
  /// When true, the bar paints with light text suited to a dark / gradient
  /// background (splash, title, custom). When false, it uses surface colors
  /// suited to a light scaffold (game screen).
  final bool onGradient;
  const CreditsBar({super.key, this.onGradient = true});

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
    final fg = onGradient ? Colors.white : colors.onSurfaceVariant;
    final muted =
        onGradient ? Colors.white.withOpacity(0.85) : colors.onSurfaceVariant;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 6),
      decoration: onGradient
          ? null
          : BoxDecoration(
              color: colors.surfaceContainerHighest,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Created by: Ir. Riovan Styx Roring',
              style: TextStyle(
                fontSize: 12,
                color: muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SocialBtn(
                  icon: Icons.music_note,
                  label: 'TikTok',
                  color: fg,
                  onTap: () => _open(_tiktok),
                ),
                _SocialBtn(
                  icon: Icons.camera_alt,
                  label: 'Instagram',
                  color: fg,
                  onTap: () => _open(_instagram),
                ),
                _SocialBtn(
                  icon: Icons.play_circle_fill,
                  label: 'YouTube',
                  color: fg,
                  onTap: () => _open(_youtube),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _SocialBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
