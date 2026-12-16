import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/prayer_day.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';

class _City {
  final String nameEn;
  final String nameAr;
  final String country;

  const _City(this.nameEn, this.nameAr, this.country);
}

class TimeTab extends StatefulWidget {
  const TimeTab({super.key});

  @override
  State<TimeTab> createState() => _TimeTabState();
}

class _TimeTabState extends State<TimeTab> {
  static const List<_City> _cities = [
    _City('Cairo', 'القاهرة', 'Egypt'),
    _City('Giza', 'الجيزة', 'Egypt'),
    _City('Alexandria', 'الإسكندرية', 'Egypt'),
    _City('Mansoura', 'المنصورة', 'Egypt'),
    _City('Aswan', 'أسوان', 'Egypt'),
    _City('Makkah', 'مكة المكرمة', 'Saudi Arabia'),
    _City('Madinah', 'المدينة المنورة', 'Saudi Arabia'),
  ];

  _City _city = _cities.first;
  late Future<PrayerDay> _future;
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _load() {
    _future = ApiService.fetchPrayerTimes(
      city: _city.nameEn,
      country: _city.country,
    );
  }

  Prayer _nextPrayer(PrayerDay day) {
    final prayers = day.prayers.where((p) => p.key != 'Sunrise').toList();
    for (final p in prayers) {
      if (p.time.isAfter(_now)) return p;
    }
    final fajr = prayers.first;
    return Prayer(
      key: fajr.key,
      nameAr: fajr.nameAr,
      nameEn: fajr.nameEn,
      time: fajr.time.add(const Duration(days: 1)),
    );
  }

  String _format12h(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  String _formatDuration(Duration d) {
    if (d.isNegative) d = Duration.zero;
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PrayerDay>(
      future: _future,
      builder: (context, snapshot) {
        return CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: TabHeader()),
            SliverToBoxAdapter(child: _citySelector()),
            if (snapshot.connectionState != ConnectionState.done)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snapshot.hasError || !snapshot.hasData)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorRetry(
                  message:
                      'Could not load prayer times.\nCheck your internet connection.',
                  onRetry: () => setState(_load),
                ),
              )
            else
              ..._content(snapshot.data!),
          ],
        );
      },
    );
  }

  Widget _citySelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.blackTransparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<_City>(
            value: _city,
            isExpanded: true,
            dropdownColor: AppColors.card,
            iconEnabledColor: AppColors.gold,
            items: _cities
                .map((c) => DropdownMenuItem<_City>(
                      value: c,
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: AppColors.gold, size: 20),
                          const SizedBox(width: 8),
                          Text(c.nameEn),
                          const Spacer(),
                          Text(c.nameAr,
                              style: const TextStyle(color: AppColors.grey)),
                        ],
                      ),
                    ))
                .toList(),
            onChanged: (c) {
              if (c == null || c == _city) return;
              setState(() {
                _city = c;
                _load();
              });
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _content(PrayerDay day) {
    final next = _nextPrayer(day);
    final remaining = next.time.difference(_now);
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        day.gregorianDate,
                        style: const TextStyle(
                          color: AppColors.black,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        const Text(
                          'Pray Time',
                          style: TextStyle(
                            color: AppColors.black,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          day.weekdayEn,
                          style: const TextStyle(
                            color: AppColors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Text(
                        toArabicDigits(day.hijriDate),
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          color: AppColors.black,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.black,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Next prayer: ${next.nameEn}  •  ${next.nameAr}',
                        style: const TextStyle(color: AppColors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDuration(remaining),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        'at ${_format12h(next.time)}',
                        style: const TextStyle(color: AppColors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SliverPadding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
        sliver: SliverToBoxAdapter(child: SectionTitle('Today\'s Prayers')),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              final p = day.prayers[i];
              final isNext = p.key == next.key && next.time.day == p.time.day;
              return _PrayerCard(
                prayer: p,
                time: _format12h(p.time),
                highlighted: isNext,
              );
            },
            childCount: day.prayers.length,
          ),
        ),
      ),
    ];
  }
}

class _PrayerCard extends StatelessWidget {
  final Prayer prayer;
  final String time;
  final bool highlighted;

  const _PrayerCard({
    required this.prayer,
    required this.time,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? AppColors.black : AppColors.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.gold : AppColors.blackTransparent,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            prayer.nameAr,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: fg,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(prayer.nameEn,
              style: TextStyle(
                  color: highlighted ? AppColors.black : AppColors.grey,
                  fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            time,
            style: TextStyle(
              color: highlighted ? AppColors.black : AppColors.gold,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
