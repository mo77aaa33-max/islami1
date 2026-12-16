import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/prayer_day.dart';
import '../models/radio_station.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 15);

  /// Quran radio stations from mp3quran.net
  static Future<List<RadioStation>> fetchRadios() async {
    final uri = Uri.parse('https://mp3quran.net/api/v3/radios?language=ar');
    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final list = (body['radios'] as List? ?? const [])
        .map((e) => RadioStation.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((r) => r.url.isNotEmpty)
        .toList();
    return list;
  }

  /// Today's prayer times (method 5 = Egyptian General Authority of Survey).
  static Future<PrayerDay> fetchPrayerTimes({
    required String city,
    required String country,
  }) async {
    final uri = Uri.https('api.aladhan.com', '/v1/timingsByCity', {
      'city': city,
      'country': country,
      'method': '5',
    });
    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return PrayerDay.fromApi(Map<String, dynamic>.from(body['data'] as Map));
  }
}
