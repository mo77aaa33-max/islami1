class Hadith {
  final int number;
  final String arabic;
  final String narrator;
  final String english;

  const Hadith({
    required this.number,
    required this.arabic,
    required this.narrator,
    required this.english,
  });

  factory Hadith.fromJson(Map<String, dynamic> json) => Hadith(
        number: json['number'] as int,
        arabic: json['arabic'] as String,
        narrator: json['narrator'] as String,
        english: json['english'] as String,
      );
}
