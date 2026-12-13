import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../listings/data/listing_repository.dart';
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
  late final Stream<List<Listing>> listings = ListingRepository().watch();
  int tab = 0;
  String query = '';
  final categories = ['طلاب','طالبات','موظفين','موظفات'];
  void openAll(String title, List<Listing> items) => Navigator.push(context, MaterialPageRoute(builder: (_) => AllListingsPage(title: title, items: items)));
  @override
  Widget build(BuildContext context) {
    final saved = tab == 3 ? context.watch<FavoritesCubit>().state : const <String>{};
    return StreamBuilder<List<Listing>>(stream: listings, builder: (context, snapshot) {
    final latest = snapshot.data ?? const <Listing>[];
    final featured = latest.where((e) => e.featured).toList();
    final results = latest.where((e) => '${e.title} ${e.area} ${e.audience} ${e.type}'.contains(query)).toList();
    return Scaffold(
      appBar: AppBar(toolbarHeight: 72, title: const Row(children: [Icon(Icons.home_work_rounded, size: 32), SizedBox(width: 8), Text('سكني', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700))]), actions: [const Row(children: [Icon(Icons.location_on_outlined, size: 19), Text('قنا')]), IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('الإشعارات')), body: const Center(child: Text('لا توجد إشعارات حاليًا'))))))]),
      body: SafeArea(child: (tab == 0 || tab == 1 || tab == 3) && snapshot.hasError ? const Center(child: Text('تعذر تحميل العقارات. تحقق من إعداد قاعدة البيانات والاتصال.')) : (tab == 0 || tab == 1 || tab == 3) && !snapshot.hasData ? const Center(child: CircularProgressIndicator()) : tab == 2 ? const PublisherPage() : tab == 4 ? const Center(child: Text('أنت تتصفح كزائر')) : tab == 3 ? ListingGrid(items: latest.where((e) => saved.contains(e.id)).toList()) : tab == 1 ? Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: TextFormField(initialValue: query, onChanged: (v) => setState(() => query = v.trim()), decoration: const InputDecoration(hintText: 'ابحث عن سكن', prefixIcon: Icon(Icons.search)))),
        Expanded(child: ListingGrid(items: results)),
      ]) : ListView(physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), padding: const EdgeInsets.only(bottom: 24), children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('أهلاً بيك في سكني', style: TextStyle(color: petrol, fontSize: 14)),
          const Text('مكانك الجديد مستنيك', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          InkWell(borderRadius: BorderRadius.circular(16), onTap: () => setState(() => tab = 1), child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(16)), child: const Row(children: [Icon(Icons.search, color: burgundy), SizedBox(width: 10), Expanded(child: Text('ابحث عن منطقة أو سكن')), Icon(Icons.tune, color: petrol)]))),
          const SizedBox(height: 14),
          if (latest.isEmpty) const Text('لا توجد إعلانات منشورة حتى الآن'),
        ])),
        ListingSection(title: 'إعلانات مميزة', items: featured, featured: true, onAll: () => openAll('إعلانات مميزة', featured)),
        ListingSection(title: 'أحدث الإعلانات', items: latest, onAll: () => openAll('كل الإعلانات', latest)),
        for (final category in categories) ListingSection(title: 'سكن $category', items: latest.where((e) => e.audience == category).toList(), onAll: () => openAll('سكن $category', latest.where((e) => e.audience == category).toList())),
      ])),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i), destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
        NavigationDestination(icon: Icon(Icons.search), label: 'البحث'),
        NavigationDestination(icon: Icon(Icons.add_circle, color: Colors.white), label: 'أضف عقارك'),
        NavigationDestination(icon: Icon(Icons.favorite_border), label: 'المفضلة'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
      ]),
    );
    });
  }
}
class ListingSection extends StatelessWidget {
  final String title;
  final List<Listing> items;
  final VoidCallback onAll;
  final bool featured;
  const ListingSection({super.key, required this.title, required this.items, required this.onAll, this.featured = false});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 18), child: Column(children: [
    Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Row(children: [if (featured) const Padding(padding: EdgeInsetsDirectional.only(end: 6), child: Icon(Icons.star_rounded, color: Color(0xffb88736))), Expanded(child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))), TextButton(onPressed: onAll, child: const Text('عرض الكل', style: TextStyle(color: burgundy)))])),
    if (items.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('لا توجد إعلانات في هذا القسم')) else SizedBox(height: featured ? 280 : 246, child: ListView.separated(physics: const BouncingScrollPhysics(), scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 18), itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(width: 12), itemBuilder: (_, i) => SizedBox(width: featured ? 300 : 218, child: CompactListingCard(listing: items[i], featured: featured)))),
  ]));
}
class AllListingsPage extends StatelessWidget {
  final String title;
  final List<Listing> items;
  const AllListingsPage({super.key, required this.title, required this.items});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: SafeArea(child: ListingGrid(items: items)));
}
class ListingGrid extends StatelessWidget {
  final List<Listing> items;
  const ListingGrid({super.key, required this.items});
  @override
  Widget build(BuildContext context) => items.isEmpty ? const Center(child: Text('لا توجد إعلانات')) : GridView.builder(physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), padding: const EdgeInsets.all(14), gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 260, mainAxisExtent: 250, crossAxisSpacing: 10, mainAxisSpacing: 12), itemCount: items.length, itemBuilder: (_, i) => CompactListingCard(listing: items[i]));
}
class CompactListingCard extends StatelessWidget {
  final Listing listing;
  final bool featured;
  const CompactListingCard({super.key, required this.listing, this.featured = false});
  @override
  Widget build(BuildContext context) {
    final saved = context.select((FavoritesCubit cubit) => cubit.state.contains(listing.id));
    return Material(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xffe9e3e5))), clipBehavior: Clip.antiAlias, child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsPage(listing: listing))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Stack(fit: StackFit.expand, children: [
        Image.network(listing.imageUrl, fit: BoxFit.cover, cacheWidth: 800, gaplessPlayback: true, frameBuilder: (context, child, frame, synchronous) => synchronous ? child : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: const Duration(milliseconds: 220), child: child), errorBuilder: (_, __, ___) => const ColoredBox(color: soft, child: Center(child: Icon(Icons.bed_outlined, size: 54, color: petrol)))),
        PositionedDirectional(top: 8, end: 8, child: Material(color: Colors.white, shape: const CircleBorder(), child: IconButton(visualDensity: VisualDensity.compact, onPressed: () => context.read<FavoritesCubit>().toggle(listing.id), icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: burgundy)))),
        if (featured) PositionedDirectional(top: 12, start: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: burgundy, borderRadius: BorderRadius.circular(8)), child: const Text('مميز', style: TextStyle(color: Colors.white)))),
      ])),
      Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${listing.price} ج / شهر', style: const TextStyle(color: burgundy, fontSize: 19, fontWeight: FontWeight.w700)),
        Text(listing.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
        Row(children: [const Icon(Icons.location_on_outlined, size: 14, color: petrol), Expanded(child: Text(listing.area, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.grey)))]),
        Text('${listing.beds} سرير • ${listing.type}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: petrol)),
      ])),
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
    const Text('التواصل غير متاح حتى تفعيل بيانات المعلن المعتمد.'),
    const SizedBox(height: 16),
    const Row(children: [Expanded(child: OutlinedButton(onPressed: null, child: Text('اتصال'))), SizedBox(width: 12), Expanded(child: FilledButton(onPressed: null, child: Text('واتساب')))]),
  ]));
}
class ListingCardPreview extends StatelessWidget {
  final Listing listing;
  const ListingCardPreview({super.key, required this.listing});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(height: 220, width: double.infinity, decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(20)), clipBehavior: Clip.antiAlias, child: Image.network(listing.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.apartment, size: 90, color: petrol))),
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
  XFile? front, back;
  final values = <String, String>{};
  String audience = 'طلاب', type = 'غرفة مشتركة';
  bool sending = false;
  Future<void> submit() async {
    if (sending || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() => sending = true);
    try {
      final db = FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: 'https://sakany-2341e-default-rtdb.firebaseio.com/');
      await db.ref('pendingProperties').push().set({
        'title': values['عنوان الإعلان'], 'area': values['المنطقة'],
        'price': int.parse(values['السعر الشهري']!), 'beds': int.parse(values['عدد الأسرة']!),
        'audience': audience, 'type': type, 'publisherName': values['الاسم بالكامل'],
        'phone': values['رقم الهاتف'], 'role': role, 'status': 'pending',
        'createdAt': ServerValue.timestamp,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال الإعلان للمراجعة. الهوية لم تُرفع بعد.')));
      Navigator.pop(context);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال الإعلان. تحقق من الاتصال وقواعد قاعدة البيانات.')));
    } finally { if (mounted) setState(() => sending = false); }
  }
  Future<void> pick(bool isFront) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (!mounted || file == null) return;
    setState(() { if (isFront) { front = file; } else { back = file; } });
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('طلب إضافة إعلان')), body: Form(key: form, child: ListView(padding: const EdgeInsets.all(16), children: [
    DropdownButtonFormField<String>(value: role, items: ['مالك','سمسار'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => role = v ?? 'مالك'), decoration: const InputDecoration(labelText: 'نوع المعلن')),
    for (final label in ['الاسم بالكامل','رقم الهاتف','عنوان الإعلان','المنطقة','السعر الشهري','عدد الأسرة'])
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextFormField(
          decoration: InputDecoration(labelText: label),
          onSaved: (v) => values[label] = v!.trim(),
          keyboardType: (label == 'السعر الشهري' || label == 'عدد الأسرة') ? TextInputType.number : label == 'رقم الهاتف' ? TextInputType.phone : TextInputType.text,
          validator: (value) {
            final v = value?.trim() ?? '';
            if (v.isEmpty) return 'هذا الحقل مطلوب';
            if (label == 'رقم الهاتف' && !RegExp(r'^01[0125][0-9]{8}$').hasMatch(v)) return 'أدخل رقم هاتف صحيح';
            if ((label == 'السعر الشهري' || label == 'عدد الأسرة') && (int.tryParse(v) ?? 0) <= 0) return 'أدخل رقمًا صحيحًا';
            return null;
          },
        ),
      ),
    const SizedBox(height: 20),
    DropdownButtonFormField<String>(value: audience, decoration: const InputDecoration(labelText: 'الفئة'), items: ['طلاب','طالبات','موظفين','موظفات'].map((e) => DropdownMenuItem(value:e, child:Text(e))).toList(), onChanged: (v) => setState(() => audience = v!)),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(value: type, decoration: const InputDecoration(labelText: 'نوع السكن'), items: ['غرفة مشتركة','غرفة خاصة','شقة كاملة','استوديو'].map((e) => DropdownMenuItem(value:e, child:Text(e))).toList(), onChanged: (v) => setState(() => type = v!)),
    const Text('سيتم إرسال بيانات الإعلان ورقم التواصل للمراجعة. صور الهوية لا تُرسل في هذه النسخة.'),
    OutlinedButton.icon(onPressed: () => pick(true), icon: const Icon(Icons.badge_outlined), label: Text(front == null ? 'اختيار وجه البطاقة' : 'تم اختيار وجه البطاقة')),
    OutlinedButton.icon(onPressed: () => pick(false), icon: const Icon(Icons.badge_outlined), label: Text(back == null ? 'اختيار ظهر البطاقة' : 'تم اختيار ظهر البطاقة')),
    FilledButton(onPressed: sending ? null : submit, child: Text(sending ? 'جاري الإرسال...' : 'إرسال الإعلان للمراجعة')),
  ])));
}
