import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../listings/domain/listing.dart';
import '../listings/presentation/listings_cubit.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0;
  String query = '', audience = '';
  final categories = ['طلاب','طالبات','موظفين','موظفات'];
  final icons = [Icons.school_outlined, Icons.school, Icons.work_outline, Icons.people_outline];
  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesCubit>().state;
    final items = demoListings.where((e) => (tab != 3 || favorites.contains(e.id)) && (tab == 3 || audience.isEmpty || e.audience == audience) && (tab == 3 || '${e.title} ${e.area} ${e.type}'.contains(query))).toList();
    return Scaffold(
      appBar: AppBar(title: const Row(children: [Icon(Icons.home_work_outlined), SizedBox(width: 8), Text('سكني', style: TextStyle(fontWeight: FontWeight.bold))]), actions: const [Padding(padding: EdgeInsets.all(16), child: Row(children: [Icon(Icons.location_on_outlined), Text('قنا')]))]),
      body: SafeArea(child: tab == 2 ? const PublisherPage() : tab == 4 ? const Center(child: Text('حسابي — وضع التصفح التجريبي')) : ListView(padding: const EdgeInsets.all(16), children: [
        if (tab == 0) Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: petrol, borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.apartment, color: Colors.white, size: 40), Text('سكنك المناسب في قنا', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)), Text('للطلبة والموظفين المغتربين', style: TextStyle(color: Colors.white))])),
        if (tab != 3) ...[
          const SizedBox(height: 16),
          TextFormField(initialValue: query, onChanged: (v) => setState(() => query = v.trim()), decoration: const InputDecoration(hintText: 'ابحث عن منطقة أو نوع السكن', prefixIcon: Icon(Icons.search))),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(4, (i) => FilterChip(avatar: Icon(icons[i], size: 18), label: Text(categories[i]), selected: audience == categories[i], onSelected: (v) => setState(() => audience = v ? categories[i] : '')))),
        ],
        const SizedBox(height: 20),
        Text(tab == 3 ? 'المفضلة' : 'أحدث الإعلانات', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const Text('بيانات تجريبية وليست عقارات متاحة فعليًا', style: TextStyle(color: Colors.grey)),
        if (items.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('لا توجد نتائج'))),
        ...items.map((e) => ListingCard(listing: e)),
      ])),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i), destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
        NavigationDestination(icon: Icon(Icons.search), label: 'البحث'),
        NavigationDestination(icon: Icon(Icons.add_circle, color: burgundy), label: 'أضف عقارك'),
        NavigationDestination(icon: Icon(Icons.favorite_border), label: 'المفضلة'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
      ]),
    );
  }
}
class ListingCard extends StatelessWidget {
  final Listing listing;
  const ListingCard({super.key, required this.listing});
  @override
  Widget build(BuildContext context) {
    final saved = context.watch<FavoritesCubit>().state.contains(listing.id);
    return Card(color: Colors.white, margin: const EdgeInsets.only(top: 14), clipBehavior: Clip.antiAlias, child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsPage(listing: listing))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Stack(children: [Container(height: 160, width: double.infinity, color: soft, child: const Icon(Icons.bed_outlined, size: 72, color: petrol)), Positioned(top: 8, left: 8, child: IconButton.filledTonal(onPressed: () => context.read<FavoritesCubit>().toggle(listing.id), icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: burgundy)))]),
      Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(listing.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), Text(listing.area), Text('${listing.beds} سرير • ${listing.type}'), Text('${listing.price} جنيه / شهر', style: const TextStyle(color: burgundy, fontSize: 20, fontWeight: FontWeight.bold))])),
    ])));
  }
}
class DetailsPage extends StatelessWidget {
  final Listing listing;
  const DetailsPage({super.key, required this.listing});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تفاصيل السكن')), body: ListView(padding: const EdgeInsets.all(16), children: [
    ListingCardPreview(listing: listing),
    const SizedBox(height: 20),
    const Text('تفاصيل السكن', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    ListTile(leading: const Icon(Icons.people_outline), title: Text('مناسب لـ ${listing.audience}')),
    ListTile(leading: const Icon(Icons.bed_outlined), title: Text('عدد الأسرة: ${listing.beds}')),
    const Text('إعلان تجريبي — التواصل غير متاح حتى الربط الحقيقي.'),
    const SizedBox(height: 16),
    const Row(children: [Expanded(child: OutlinedButton(onPressed: null, child: Text('اتصال'))), SizedBox(width: 12), Expanded(child: FilledButton(onPressed: null, child: Text('واتساب')))]),
  ]));
}
class ListingCardPreview extends StatelessWidget {
  final Listing listing;
  const ListingCardPreview({super.key, required this.listing});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(height: 220, width: double.infinity, decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.apartment, size: 90, color: petrol)),
    const SizedBox(height: 16),
    Text(listing.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    Text(listing.area),
    Text('${listing.price} جنيه / شهر', style: const TextStyle(fontSize: 24, color: burgundy, fontWeight: FontWeight.bold)),
  ]);
}
class PublisherPage extends StatelessWidget {
  const PublisherPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    const Icon(Icons.add_home_work_outlined, size: 110, color: burgundy),
    const Text('اعرض سكنك في قنا', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
    const ListTile(leading: Icon(Icons.bolt), title: Text('وصول للطلاب والموظفين')),
    const ListTile(leading: Icon(Icons.bar_chart), title: Text('زيادة فرص التأجير')),
    const ListTile(leading: Icon(Icons.shield_outlined), title: Text('إدارة إعلاناتك')),
    FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DraftPage())), child: const Text('إضافة إعلان جديد')),
  ]);
}
class DraftPage extends StatefulWidget {
  const DraftPage({super.key});
  @override
  State<DraftPage> createState() => _DraftPageState();
}
class _DraftPageState extends State<DraftPage> {
  final form = GlobalKey<FormState>();
  String role = 'مالك';
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('إضافة إعلان تجريبي')), body: Form(key: form, child: ListView(padding: const EdgeInsets.all(16), children: [
    DropdownButtonFormField<String>(value: role, items: ['مالك','سمسار'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => role = v ?? 'مالك'), decoration: const InputDecoration(labelText: 'نوع المعلن')),
    for (final label in ['عنوان الإعلان','المنطقة','السعر الشهري']) Padding(padding: const EdgeInsets.only(top: 12), child: TextFormField(decoration: InputDecoration(labelText: label), keyboardType: label == 'السعر الشهري' ? TextInputType.number : TextInputType.text, validator: (v) => v == null || v.trim().isEmpty || (label == 'السعر الشهري' && (int.tryParse(v.trim()) ?? 0) <= 0) ? 'أدخل قيمة صحيحة' : null)),
    const SizedBox(height: 20),
    FilledButton(onPressed: () { if (form.currentState!.validate()) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم التحقق من الحقول فقط؛ لم يتم حفظ أو نشر الإعلان'))); }, child: const Text('معاينة البيانات')),
  ])));
}
