class Prayer {
  final String key; // Fajr, Dhuhr ...
  final String nameAr;
  final String nameEn;
  final DateTime time;

  const Prayer({
    required this.key,
    required this.nameAr,
    required this.nameEn,
    required this.time,
  });
}

class PrayerDay {
  final List<Prayer> prayers;
  final String gregorianDate; // e.g. 06 Dec 2026
  final String weekdayEn;
  final String weekdayAr;
  final String hijriDate; // e.g. ١٥ جمادى الآخرة ١٤٤٨

  const PrayerDay({
    required this.prayers,
    required this.gregorianDate,
    required this.weekdayEn,
    required this.weekdayAr,
    required this.hijriDate,
  });

  static const Map<String, String> _arabicNames = {
    'Fajr': 'الفجر',
    'Sunrise': 'الشروق',
    'Dhuhr': 'الظهر',
    'Asr': 'العصر',
    'Maghrib': 'المغرب',
    'Isha': 'العشاء',
  };

  /// Parses the response of api.aladhan.com /v1/timingsByCity.
  factory PrayerDay.fromApi(Map<String, dynamic> data) {
    final timings = Map<String, dynamic>.from(data['timings'] as Map);
    final date = Map<String, dynamic>.from(data['date'] as Map);
    final hijri = Map<String, dynamic>.from(date['hijri'] as Map);
    final gregorian = Map<String, dynamic>.from(date['gregorian'] as Map);
    final now = DateTime.now();

    final prayers = _arabicNames.entries.map((e) {
      final raw = (timings[e.key] ?? '00:00').toString().split(' ').first;
      final parts = raw.split(':');
      final time = DateTime(
        now.year,
        now.month,
        now.day,
        int.tryParse(parts[0]) ?? 0,
        int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
      );
      return Prayer(key: e.key, nameAr: e.value, nameEn: e.key, time: time);
    }).toList();

    final hijriMonth = Map<String, dynamic>.from(hijri['month'] as Map);
    final hijriWeekday = Map<String, dynamic>.from(hijri['weekday'] as Map);
    final gregWeekday = Map<String, dynamic>.from(gregorian['weekday'] as Map);

    return PrayerDay(
      prayers: prayers,
      gregorianDate: (date['readable'] ?? '').toString(),
      weekdayEn: (gregWeekday['en'] ?? '').toString(),
      weekdayAr: (hijriWeekday['ar'] ?? '').toString(),
      hijriDate: '${hijri['day']} ${hijriMonth['ar']} ${hijri['year']}',
    );
  }
}
