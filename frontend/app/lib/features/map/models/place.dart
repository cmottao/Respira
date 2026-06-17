class Place {
  final String id;
  final String name;
  final String type;
  final String address;
  final double lat;
  final double lon;
  final double distanceKm;

  const Place({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.lat,
    required this.lon,
    required this.distanceKm,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    final coords = json['coordinates'] as Map<String, dynamic>;
    return Place(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Sin nombre',
      type: json['type'] as String? ?? 'other',
      address: json['address'] as String? ?? '',
      lat: (coords['lat'] as num).toDouble(),
      lon: (coords['lon'] as num).toDouble(),
      distanceKm: (json['distance_km'] as num).toDouble(),
    );
  }
}
