import 'advertiser_page.dart';
import 'publisher_account.dart';
import 'booking_page.dart' show ContactBooking;
import 'dart:convert';
import 'package:flutter/material.dart';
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
    return StreamBuilder<List<Listing>>(stream: listings, builder: (context, snapshot) {
    final latest = snapshot.data ?? const <Listing>[];
    final featured = latest.where((e) => e.featured).toList();
    final results = latest.where((e) => '${e.title} ${e.area} ${e.audience} ${e.type}'.contains(query)).toList();
    return Scaffold(
      appBar: AppBar(toolbarHeight: 72, title: const Row(children: [Icon(Icons.home_work_rounded, size: 32), SizedBox(width: 8), Text('سكني', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700))]), actions: [const Row(children: [Icon(Icons.location_on_outlined, size: 19), Text('قنا')]), IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('الإشعارات')), body: const Center(child: Text('لا توجد إشعارات حاليًا'))))))]),
      body: SafeArea(child: (tab == 0 || tab == 1) && snapshot.hasError ? const Center(child: Text('تعذر تحميل العقارات. تحقق من إعداد قاعدة البيانات والاتصال.')) : (tab == 0 || tab == 1) && !snapshot.hasData ? const Center(child: CircularProgressIndicator()) : tab == 2 ? const PublisherPage() : tab == 4 ? const AccountPage() : tab == 3 ? BlocBuilder<FavoritesCubit, Set<String>>(builder: (context, saved) => snapshot.hasError ? const Center(child: Text('تعذر تحميل العقارات')) : !snapshot.hasData ? const Center(child: CircularProgressIndicator()) : ListingGrid(items: latest.where((e) => saved.contains(e.id)).toList())) : tab == 1 ? Column(children: [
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
        NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'المفضلة'),
        NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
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
        PropertyPhoto(value: listing.cover),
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
    if (listing.photos.length > 1) SizedBox(height: 100, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: listing.photos.length, separatorBuilder: (_, __) => const SizedBox(width: 8), itemBuilder: (_, i) => SizedBox(width: 140, child: PropertyPhoto(value: listing.photos[i])))),
    const SizedBox(height: 20),
    if (listing.role.isNotEmpty) Text('نوع المعلن: ${listing.role}'),
    if (listing.description.isNotEmpty) Text(listing.description),
    if (listing.amenities.isNotEmpty) Text(listing.amenities.join(' • ')),
    const Text('تفاصيل السكن', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    ListTile(leading: const Icon(Icons.people_outline), title: Text('مناسب لـ ${listing.audience}')),
    ListTile(leading: const Icon(Icons.bed_outlined), title: Text('عدد الأسرة: ${listing.beds}')),
    ContactBooking(listing: listing),
  ]));
}
class ListingCardPreview extends StatelessWidget {
  final Listing listing;
  const ListingCardPreview({super.key, required this.listing});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(height: 220, width: double.infinity, decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(20)), clipBehavior: Clip.antiAlias, child: PropertyPhoto(value: listing.cover)),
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
    FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PublisherAccountPage())), child: const Text('إضافة إعلان جديد')),
  ]);
}

class PropertyPhoto extends StatelessWidget {
  final String value;
  const PropertyPhoto({super.key, required this.value});
  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(color: soft, child: Center(child: Icon(Icons.bed_outlined, size: 54, color: petrol)));
    if (value.isEmpty) return fallback;
    if (value.startsWith('https://')) return Image.network(value, fit: BoxFit.cover, cacheWidth: 800, errorBuilder: (_, __, ___) => fallback);
    try { return Image.memory(base64Decode(value), fit: BoxFit.cover, cacheWidth: 800, errorBuilder: (_, __, ___) => fallback); } catch (_) { return fallback; }
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  void openInfo(BuildContext context, String title, IconData icon, String body) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
        Icon(icon, size: 64, color: burgundy),
        const SizedBox(height: 20),
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: burgundy)),
        const SizedBox(height: 16),
        Text(body, style: const TextStyle(fontSize: 16, height: 1.9)),
      ])),
    )));
  }

  Widget item(BuildContext context, IconData icon, String title, String subtitle, String body) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    leading: Container(width: 46, height: 46, decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: burgundy)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
    trailing: const Icon(Icons.chevron_left, color: Colors.grey),
    onTap: () => openInfo(context, title, icon, body),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
    child: ConstrainedBox(constraints: BoxConstraints(minHeight: (constraints.maxHeight - 36).clamp(0.0, double.infinity).toDouble()), child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('حسابي', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: burgundy, borderRadius: BorderRadius.circular(22)), child: const Row(children: [
          CircleAvatar(radius: 30, backgroundColor: Colors.white, foregroundColor: burgundy, child: Icon(Icons.person_outline, size: 32)),
          SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('أهلاً بك في سكني', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('تتصفح التطبيق كزائر', style: TextStyle(color: Colors.white70)),
          ])),
        ])),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PublisherAccountPage())), icon: const Icon(Icons.business_center_outlined), label: const Text('حساب المعلن وإدارة العقارات')),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdvertiserPage())), icon: const Icon(Icons.business_center_outlined), label: const Text('حساب المعلن وإعلاناتي')),
        const SizedBox(height: 24),
        const Text('عن سكني', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Material(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xffe9e3e5))), clipBehavior: Clip.antiAlias, child: Column(children: [
          item(context, Icons.info_outline, 'عن التطبيق', 'تعرف على سكني وخدماته', 'سكني منصة تساعد الباحثين عن سكن في قنا على تصفح العقارات ومقارنة الأسعار والتواصل مع المعلنين وإرسال طلبات الحجز. يمكن تصفح الإعلانات دون إنشاء حساب. يرجى التحقق من العقار والمعلن قبل دفع أي مبالغ.'),
          const Divider(height: 1, indent: 16, endIndent: 16),
          item(context, Icons.privacy_tip_outlined, 'سياسة الخصوصية', 'كيف نتعامل مع بياناتك', 'نحترم خصوصيتك في سكني ونعمل على حماية بياناتك الشخصية.\n\n١. البيانات التي نجمعها\nيمكنك تصفح العقارات دون إنشاء حساب. عند تقديم إعلان أو طلب حجز، نجمع البيانات التي تقدمها، ومنها الاسم ورقم الهاتف وتفاصيل العقار وصوره وبيانات الحجز. تُستخدم الكاميرا أو معرض الصور عند اختيارك إضافة صور.\n\n٢. استخدام البيانات\nنستخدم البيانات لتشغيل خدمات سكني وإدارة الإعلانات وطلبات الحجز والتواصل بشأنها والحد من إساءة الاستخدام.\n\n٣. مشاركة البيانات\nتظهر تفاصيل الإعلانات المعتمدة للعامة، وتُنشر أرقام التواصل بموافقة المعلن. نستعين بمقدمي خدمات الاستضافة ومعالجة البيانات لتشغيل المنصة، وقد نفصح عن البيانات عند وجود التزام قانوني. عند اختيار التواصل عبر واتساب أو الهاتف، تخضع تلك الخدمة لسياساتها الخاصة.\n\n٤. حماية البيانات\nنستخدم اتصالات مشفرة وضوابط للوصول إلى البيانات غير العامة، ولا يمكن ضمان الحماية المطلقة لأي خدمة إلكترونية.\n\n٥. الاحتفاظ بالبيانات وحقوقك\nيمكنك طلب الاطلاع على بياناتك أو تصحيحها أو حذفها. قد يلزم الاحتفاظ ببعض البيانات للوفاء بالالتزامات القانونية أو تسوية النزاعات.\n\n٦. تحديث السياسة\nتُنشر أي تعديلات على سياسة الخصوصية داخل التطبيق.\n\nالمسؤول عن التطبيق: Omar Gad Elkareem.'),
          const Divider(height: 1, indent: 16, endIndent: 16),
          item(context, Icons.visibility_outlined, 'رؤيتنا', 'سكن مناسب بسهولة', 'نسعى إلى تسهيل الوصول إلى السكن المناسب للطلاب والموظفين والمغتربين، وربط الباحثين عن سكن بالملاك والمعلنين بطريقة واضحة وسهلة، بدءًا من قنا والتوسع تدريجيًا.'),
        ])),
      ]),
      const Padding(padding: EdgeInsets.only(top: 36), child: Column(children: [
        Text('الإصدار 0.1.0', style: TextStyle(color: Colors.grey, fontSize: 12)),
        SizedBox(height: 12),
        Text('Developed by', style: TextStyle(color: Colors.grey, fontSize: 12)),
        Text('Omar Gad Elkareem', textDirection: TextDirection.ltr, style: TextStyle(color: burgundy, fontSize: 17, fontWeight: FontWeight.bold)),
        Text('Software Engineer', style: TextStyle(color: petrol, fontSize: 13)),
        SizedBox(height: 8),
        Icon(Icons.favorite, color: Colors.red, size: 22),
      ])),
    ])),
  ));
}
