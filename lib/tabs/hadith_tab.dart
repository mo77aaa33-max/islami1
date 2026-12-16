import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../models/hadith.dart';
import '../screens/hadith_details_screen.dart';
import '../widgets/common.dart';

/// Loads the 42 hadiths of Imam An-Nawawi once and caches them.
class HadithRepository {
  static List<Hadith>? _cache;

  static Future<List<Hadith>> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString(AppAssets.hadithJson);
    final list = (jsonDecode(raw) as List)
        .map((e) => Hadith.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    _cache = list;
    return list;
  }
}

class HadithTab extends StatefulWidget {
  const HadithTab({super.key});

  @override
  State<HadithTab> createState() => _HadithTabState();
}

class _HadithTabState extends State<HadithTab> {
  late final Future<List<Hadith>> _future = HadithRepository.load();
  final PageController _controller = PageController(viewportFraction: 0.84);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TabHeader(),
        const Text(
          'الأربعون النووية',
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: FutureBuilder<List<Hadith>>(
            future: _future,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final hadiths = snapshot.data!;
              return Column(
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: hadiths.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: _HadithCard(
                          hadith: hadiths[i],
                          onOpen: () => Navigator.pushNamed(
                            context,
                            HadithDetailsScreen.routeName,
                            arguments: hadiths[i],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      '${_page + 1} / ${hadiths.length}',
                      style: const TextStyle(color: AppColors.grey),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HadithCard extends StatelessWidget {
  final Hadith hadith;
  final VoidCallback onOpen;

  const _HadithCard({required this.hadith, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.12,
              child: Image.asset(
                AppAssets.pattern,
                repeat: ImageRepeat.repeat,
                color: AppColors.black,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            child: Column(
              children: [
                Text(
                  'الحديث ${toArabicDigits(hadith.number)}',
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      hadith.arabic,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 17,
                        height: 1.9,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: AppColors.gold,
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: onOpen,
                  icon: const Icon(Icons.translate_rounded),
                  label: const Text('Read with translation'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
