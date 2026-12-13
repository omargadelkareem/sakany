class Listing {
  final String id, title, area, audience, type;
  final int price, beds;
  final bool featured;
  final String imageUrl;
  final int createdAt;
  final List<String> photos, amenities;
  final String role, description;
  String get cover => photos.isNotEmpty ? photos.first : imageUrl;
  const Listing(this.id, this.title, this.area, this.audience, this.type, this.price, this.beds, {this.photos = const [], this.amenities = const [], this.role = '', this.description = '', this.featured = false, this.createdAt = 0, required this.imageUrl});
  factory Listing.fromMap(String id, Map data) => Listing(id, data['title'] as String, data['area'] as String, data['audience'] as String, data['type'] as String, (data['price'] as num).toInt(), (data['beds'] as num).toInt(), photos: strings(data['photos']), amenities: strings(data['amenities']), role: data['role'] as String? ?? '', description: data['description'] as String? ?? '', imageUrl: data['imageUrl'] as String? ?? '', featured: data['featured'] == true, createdAt: (data['createdAt'] as num?)?.toInt() ?? 0);
  static List<String> strings(dynamic value) => value is List ? value.whereType<String>().toList() : value is Map ? value.values.whereType<String>().toList() : const [];
}
