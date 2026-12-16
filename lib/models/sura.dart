class Sura {
  final int number;
  final String nameAr;
  final String nameEn;
  final String meaning;
  final int versesCount;
  final bool isMeccan;

  const Sura({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.meaning,
    required this.versesCount,
    required this.isMeccan,
  });

  /// Every sura except Al-Fatihah (where it is verse 1) and At-Tawbah
  /// starts with the Basmala.
  bool get showBasmala => number != 1 && number != 9;
}
