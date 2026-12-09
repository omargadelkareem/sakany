class Listing {
  final String id, title, area, audience, type;
  final int price, beds;
  final bool featured;
  final String imageUrl;
  final int createdAt;
  const Listing(this.id, this.title, this.area, this.audience, this.type, this.price, this.beds, {this.featured = false, this.createdAt = 0, required this.imageUrl});
  factory Listing.fromMap(String id, Map data) => Listing(id, data['title'] as String, data['area'] as String, data['audience'] as String, data['type'] as String, (data['price'] as num).toInt(), (data['beds'] as num).toInt(), imageUrl: data['imageUrl'] as String? ?? '', featured: data['featured'] == true, createdAt: (data['createdAt'] as num?)?.toInt() ?? 0);
}
