class Listing {
  final String id, title, area, audience, type;
  final int price, beds;
  const Listing(this.id, this.title, this.area, this.audience, this.type, this.price, this.beds);
}
const demoListings = [
  Listing('1','غرفة مشتركة للطلاب','بالقرب من الجامعة','طلاب','غرفة مشتركة',850,2),
  Listing('2','غرفة خاصة للطالبات','مدينة قنا','طالبات','غرفة خاصة',1200,1),
  Listing('3','شقة مفروشة للموظفين','وسط قنا','موظفين','شقة كاملة',3000,3),
  Listing('4','غرفة للموظفات','مدينة قنا','موظفات','غرفة خاصة',1500,1),
];
