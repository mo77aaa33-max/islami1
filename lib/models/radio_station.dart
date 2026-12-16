class RadioStation {
  final int id;
  final String name;
  final String url;

  const RadioStation({required this.id, required this.name, required this.url});

  factory RadioStation.fromJson(Map<String, dynamic> json) => RadioStation(
        id: (json['id'] as num).toInt(),
        name: (json['name'] ?? '').toString().trim(),
        url: (json['url'] ?? '').toString(),
      );
}
