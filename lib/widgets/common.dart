import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Dark background with a faint golden geometric pattern.
class PatternBackground extends StatelessWidget {
  final Widget child;

  const PatternBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppColors.background)),
        Positioned.fill(
          child: Opacity(
            opacity: 0.07,
            child: Image.asset(
              AppAssets.pattern,
              repeat: ImageRepeat.repeat,
              scale: 1.4,
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Mosque silhouette + app name shown at the top of each tab.
class TabHeader extends StatelessWidget {
  const TabHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        children: [
          Image.asset(AppAssets.mosque, height: 92),
          const SizedBox(height: 4),
          const Text(
            'ISLAMI',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.white,
      ),
    );
  }
}

/// Error message with a retry button (used for network tabs).
class ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorRetry({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: AppColors.gold, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.grey, fontSize: 15),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.black,
              ),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small 8-point star badge with a number in it (sura / verse numbers).
class NumberBadge extends StatelessWidget {
  final String text;
  final double size;

  const NumberBadge({super.key, required this.text, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: 0.785398, // 45°
            child: Container(
              width: size * 0.7,
              height: size * 0.7,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gold, width: 1.5),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Container(
            width: size * 0.7,
            height: size * 0.7,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.gold, width: 1.5),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Text(
            text,
            style: TextStyle(
              color: AppColors.white,
              fontSize: size * 0.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
