import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../widgets/common.dart';

class SebhaTab extends StatefulWidget {
  const SebhaTab({super.key});

  @override
  State<SebhaTab> createState() => _SebhaTabState();
}

class _SebhaTabState extends State<SebhaTab> {
  static const List<String> _azkar = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
  ];
  static const int _perZikr = 33;

  int _count = 0; // count for the current zikr (0..32)
  int _zikrIndex = 0;
  int _total = 0;
  double _turns = 0;

  void _onTap() {
    HapticFeedback.lightImpact();
    setState(() {
      _turns += 1 / _perZikr;
      _total++;
      _count++;
      if (_count == _perZikr) {
        _count = 0;
        _zikrIndex = (_zikrIndex + 1) % _azkar.length;
        HapticFeedback.mediumImpact();
      }
    });
  }

  void _reset() {
    setState(() {
      _count = 0;
      _zikrIndex = 0;
      _total = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final sebhaSize = width * 0.82;
    return SingleChildScrollView(
      child: Column(
        children: [
          const TabHeader(),
          const Text(
            'سَبِّحِ ٱسۡمَ رَبِّكَ ٱلۡأَعۡلَى',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppFonts.quran,
              fontSize: 30,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _onTap,
            child: SizedBox(
              width: sebhaSize,
              height: sebhaSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedRotation(
                    turns: _turns,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    child: Image.asset(AppAssets.sebha, width: sebhaSize),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(
                          _azkar[_zikrIndex],
                          key: ValueKey(_zikrIndex),
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        toArabicDigits(_count),
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                      Text(
                        'من ${toArabicDigits(_perZikr)}',
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the beads to count',
            style: TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.blackTransparent,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.gold),
                    ),
                    child: Column(
                      children: [
                        const Text('Total',
                            style: TextStyle(color: AppColors.grey)),
                        Text(
                          '$_total',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 72,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _total == 0 ? null : _reset,
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('Reset'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
