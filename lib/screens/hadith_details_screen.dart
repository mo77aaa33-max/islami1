import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/hadith.dart';
import '../widgets/common.dart';

class HadithDetailsScreen extends StatelessWidget {
  static const String routeName = '/hadith-details';

  const HadithDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hadith = ModalRoute.of(context)!.settings.arguments as Hadith;
    return Scaffold(
      appBar: AppBar(title: Text('Hadith ${hadith.number}')),
      body: PatternBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(
              'الحديث ${toArabicDigits(hadith.number)}',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _Box(
              child: Text(
                hadith.arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.justify,
                style: const TextStyle(fontSize: 19, height: 2.0),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'English translation',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            _Box(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hadith.narrator,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      fontStyle: FontStyle.italic,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hadith.english,
                    style: const TextStyle(fontSize: 16, height: 1.7),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final Widget child;

  const _Box({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blackTransparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x66E2BE7F)),
      ),
      child: child,
    );
  }
}
