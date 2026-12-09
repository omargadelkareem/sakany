class Listing {
  final String id, title, area, audience, type;
  final int price, beds;
  final bool featured;
  final String imageUrl;
  const Listing(this.id, this.title, this.area, this.audience, this.type, this.price, this.beds, {this.featured = false, required this.imageUrl});
}
const room = 'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?w=800&fit=crop';
const flat = 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800&fit=crop';
const bed = 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=800&fit=crop';
const demoListings = [
  Listing('1','غرفة مشتركة للطلاب','بالقرب من الجامعة','طلاب','غرفة مشتركة',850,2,imageUrl: room,featured:true),
  Listing('2','غرفة خاصة للطالبات','مدينة قنا','طالبات','غرفة خاصة',1200,1,imageUrl: bed),
  Listing('3','شقة مفروشة للموظفين','وسط قنا','موظفين','شقة كاملة',3000,3,imageUrl: flat,featured:true),
  Listing('4','غرفة للموظفات','مدينة قنا','موظفات','غرفة خاصة',1500,1,imageUrl: room),
  Listing('5','سكن طلاب مفروش','قنا','طلاب','غرفة مشتركة',950,2,imageUrl: bed),
  Listing('6','شقة مشتركة للطالبات','قنا','طالبات','شقة كاملة',1400,3,imageUrl: flat,featured:true),
  Listing('7','استوديو للموظفين','قنا','موظفين','استوديو',2200,1,imageUrl: room),
  Listing('8','سكن هادئ للموظفات','قنا','موظفات','غرفة خاصة',1700,1,imageUrl: bed),
];
