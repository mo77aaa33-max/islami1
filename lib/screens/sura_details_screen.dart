import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../models/sura.dart';
import '../widgets/common.dart';

class SuraDetailsScreen extends StatefulWidget {
  static const String routeName = '/sura-details';

  const SuraDetailsScreen({super.key});

  @override
  State<SuraDetailsScreen> createState() => _SuraDetailsScreenState();
}

class _SuraDetailsScreenState extends State<SuraDetailsScreen> {
  late Sura _sura;
  Future<List<String>>? _verses;
  double _fontSize = 22;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_verses == null) {
      _sura = ModalRoute.of(context)!.settings.arguments as Sura;
      _verses = _loadVerses(_sura.number);
    }
  }

  Future<List<String>> _loadVerses(int number) async {
    final text = await rootBundle.loadString(AppAssets.suraFile(number));
    return text
        .split('\n')
        .map((v) => v.trim())
        .where((v) => v.isNotEmpty)
        .toList();
  }

  void _changeFont(double delta) {
    setState(() => _fontSize = (_fontSize + delta).clamp(16.0, 34.0).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_sura.nameEn),
        actions: [
          IconButton(
            tooltip: 'Smaller text',
            onPressed: () => _changeFont(-2),
            icon: const Icon(Icons.text_decrease_rounded),
          ),
          IconButton(
            tooltip: 'Bigger text',
            onPressed: () => _changeFont(2),
            icon: const Icon(Icons.text_increase_rounded),
          ),
        ],
      ),
      body: PatternBackground(
        child: FutureBuilder<List<String>>(
          future: _verses,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return const Center(child: Text('Could not load this sura'));
            }
            final verses = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: verses.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) return _SuraHeader(sura: _sura);
                return _VerseCard(
                  text: verses[i - 1],
                  number: i,
                  fontSize: _fontSize,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SuraHeader extends StatelessWidget {
  final Sura sura;

  const _SuraHeader({required this.sura});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.gold, width: 1.5),
              borderRadius: BorderRadius.circular(16),
              color: AppColors.goldTransparent,
            ),
            child: Column(
              children: [
                Text(
                  'سورة ${sura.nameAr}',
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${sura.isMeccan ? 'مكية' : 'مدنية'} • آياتها ${toArabicDigits(sura.versesCount)}',
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(color: AppColors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
          if (sura.showBasmala) ...[
            const SizedBox(height: 16),
            const Text(
              'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppFonts.quran,
                fontSize: 26,
                color: AppColors.gold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  final String text;
  final int number;
  final double fontSize;

  const _VerseCard({
    required this.text,
    required this.number,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.blackTransparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x66E2BE7F)),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$text '),
            TextSpan(
              text: '﴿${toArabicDigits(number)}﴾',
              style: const TextStyle(color: AppColors.gold),
            ),
          ],
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppFonts.quran,
          fontSize: fontSize,
          height: 2.0,
          color: AppColors.white,
        ),
      ),
    );
  }
}
