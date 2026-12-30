class City {
  const City(this.label, this.latitude, this.longitude);

  final String label;
  final double latitude;
  final double longitude;

  String get key => '$latitude,$longitude';
  Map<String, dynamic> toJson() => {
    'name': label,
    'latitude': latitude,
    'longitude': longitude,
  };

  factory City.fromJson(Map<String, dynamic> json) {
    final parts = [
      json['name'] as String,
      json['admin1'] as String?,
      json['country'] as String?,
    ];
    // Some cities have the same name as their region.
    final label = parts.whereType<String>().toSet().join(', ');
    return City(
      label,
      (json['latitude'] as num).toDouble(),
      (json['longitude'] as num).toDouble(),
    );
  }
}
