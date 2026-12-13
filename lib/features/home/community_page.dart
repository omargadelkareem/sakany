import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'booking_page.dart';

const Color burgundy = Color(0xff800020);

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});
  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  String category = 'الكل', query = '';
  final categories = ['الكل', 'مطلوب سكن', 'شريك سكن', 'استفسارات'];
  Future<void> compose({String? postId}) async {
    final result = await showDialog<Map<String, String>>(
        context: context,
        builder: (_) => _Compose(
            categories: categories.skip(1).toList(), comment: postId != null));
    if (result == null || !mounted) return;
    try {
      await sakanyDb
          .ref(postId == null
              ? 'pendingCommunityPosts'
              : 'pendingCommunityComments/$postId')
          .push()
          .set({...result, 'createdAt': ServerValue.timestamp});
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تم الإرسال للمراجعة')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تعذر الإرسال')));
      }
    }
  }

  final feed = sakanyDb.ref('communityPosts').limitToLast(100).onValue;
  Widget contact(Map p) {
    final phone = p['contactPhone']?.toString() ?? '';
    if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(phone)) {
      return const SizedBox.shrink();
    }
    return TextButton.icon(
        onPressed: () async {
          try {
            if (await launchUrl(Uri.https('wa.me', '/20${phone.substring(1)}'))) {
              return;
            }
          } catch (_) {}
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('تعذر فتح واتساب')));
          }
        },
        icon: const Icon(Icons.chat_outlined, color: Colors.green, size: 18),
        label: const Text('تواصل', style: TextStyle(color: Colors.green)));
  }

  Widget avatar(Map p, {double radius = 22}) {
    final n = p['name']?.toString().trim() ?? '';
    return CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xffede2e6),
        foregroundColor: burgundy,
        child: Text(n.isEmpty ? '؟' : n.characters.first));
  }

  void comments(String id) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: .75,
            minChildSize: .4,
            maxChildSize: .95,
            builder: (ctx, controller) => Column(children: [
                  const Text('التعليقات',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Expanded(
                      child: StreamBuilder<DatabaseEvent>(
                          stream: sakanyDb
                              .ref('communityComments/$id')
                              .limitToLast(100)
                              .onValue,
                          builder: (_, s) {
                            if (s.hasError) {
                              return const Center(
                                  child: Text('تعذر تحميل التعليقات'));
                            }
                            if (!s.hasData) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }
                            final items = s.data!.snapshot.children
                                .where((x) => x.value is Map)
                                .toList();
                            return ListView.builder(
                                controller: controller,
                                itemCount: items.length,
                                itemBuilder: (_, i) {
                                  final p = items[i].value as Map;
                                  return Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            avatar(p, radius: 18),
                                            const SizedBox(width: 10),
                                            Expanded(
                                                child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                  Container(
                                                      width: double.infinity,
                                                      padding:
                                                          const EdgeInsets.all(
                                                              12),
                                                      decoration: BoxDecoration(
                                                          color: const Color(
                                                              0xfff5f5f5),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      16)),
                                                      child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text('${p['name']}',
                                                                style: const TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold)),
                                                            Text('${p['text']}')
                                                          ])),
                                                  contact(p)
                                                ]))
                                          ]));
                                });
                          })),
                  SafeArea(
                      child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: FilledButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                compose(postId: id);
                              },
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('اكتب تعليقك'))))
                ])));
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<DatabaseEvent>(
      stream: feed,
      builder: (context, s) {
        final posts = (s.data?.snapshot.children ?? const <DataSnapshot>[])
            .where((e) => e.value is Map)
            .where((e) {
              final p = e.value as Map;
              return (category == 'الكل' || p['category'] == category) &&
                  ('${p['text']} ${p['name']}'.contains(query));
            })
            .toList()
            .reversed
            .toList();
        return CustomScrollView(
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('مجتمع سكني',
                                style: TextStyle(
                                    fontSize: 27,
                                    fontWeight: FontWeight.w700,
                                    color: burgundy)),
                            const Text('مكان يجمعك بالناس اللي شبهك',
                                style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 14),
                            Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                    color: const Color(0xfff8eff2),
                                    borderRadius: BorderRadius.circular(20)),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const Row(children: [
                                        CircleAvatar(
                                            backgroundColor: burgundy,
                                            foregroundColor: Colors.white,
                                            child: Icon(Icons.person_outline)),
                                        SizedBox(width: 12),
                                        Expanded(
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                              Text('بتدور على سكن؟',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 18)),
                                              Text('شارك طلبك مع مجتمع سكني')
                                            ]))
                                      ]),
                                      const SizedBox(height: 12),
                                      FilledButton.icon(
                                          onPressed: () => compose(),
                                          icon: const Icon(Icons.add),
                                          label: const Text('إنشاء منشور'))
                                    ])),
                            const SizedBox(height: 12),
                            TextField(
                                onChanged: (v) =>
                                    setState(() => query = v.trim()),
                                decoration: const InputDecoration(
                                    hintText: 'ابحث في المجتمع',
                                    prefixIcon: Icon(Icons.search))),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                    children: categories
                                        .map((c) => Padding(
                                            padding: const EdgeInsetsDirectional
                                                .only(end: 6),
                                            child: ChoiceChip(
                                                label: Text(c,
                                                    style: TextStyle(
                                                        color: category == c
                                                            ? Colors.white
                                                            : burgundy)),
                                                selectedColor: burgundy,
                                                showCheckmark: false,
                                                selected: category == c,
                                                onSelected: (_) => setState(
                                                    () => category = c))))
                                        .toList()))
                          ]))),
              if (s.hasError)
                const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text('تعذر تحميل المجتمع')))
              else if (!s.hasData)
                const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()))
              else if (posts.isEmpty)
                const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text('لا توجد منشورات بعد')))
              else
                SliverList(
                    delegate: SliverChildBuilderDelegate((context, i) {
                  final e = posts[i], p = e.value as Map;
                  return Container(
                      key: ValueKey(e.key),
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xffeee6e9))),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              avatar(p),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text('${p['name']}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    const Text('قنا',
                                        style: TextStyle(color: Colors.grey))
                                  ])),
                              const Icon(Icons.groups_outlined, color: burgundy)
                            ]),
                            const SizedBox(height: 12),
                            Text('${p['category']}',
                                style: const TextStyle(
                                    color: burgundy,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text('${p['text']}',
                                style:
                                    const TextStyle(fontSize: 16, height: 1.6)),
                            const Divider(height: 24),
                            Row(children: [
                              TextButton.icon(
                                  onPressed: () => comments(e.key!),
                                  icon: const Icon(Icons.chat_bubble_outline),
                                  label: const Text('التعليقات')),
                              const Spacer(),
                              contact(p)
                            ])
                          ]));
                }, childCount: posts.length))
            ]);
      });
}

class _Compose extends StatefulWidget {
  final List<String> categories;
  final bool comment;
  const _Compose({required this.categories, required this.comment});
  @override
  State<_Compose> createState() => _ComposeState();
}

class _ComposeState extends State<_Compose> {
  final name = TextEditingController();
  final text = TextEditingController();
  final phone = TextEditingController();
  final form = GlobalKey<FormState>();
  bool consent = false;
  late String category = widget.categories.first;
  @override
  void dispose() {
    name.dispose();
    text.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.comment ? 'تعليق جديد' : 'منشور جديد'),
        content: SingleChildScrollView(
            child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('الاسم والمحتوى سيظهران للعامة بعد المراجعة.'),
                    TextFormField(
                        controller: name,
                        maxLength: 80,
                        decoration:
                            const InputDecoration(labelText: 'اسم العرض'),
                        validator: (v) =>
                            (v ?? '').trim().isEmpty ? 'اكتب اسمك' : null),
                    if (!widget.comment)
                      DropdownButton<String>(
                          value: category,
                          items: widget.categories
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => category = v);
                          }),
                    TextFormField(
                        controller: text,
                        maxLength: 1000,
                        maxLines: 4,
                        decoration: const InputDecoration(labelText: 'المحتوى'),
                        validator: (v) =>
                            (v ?? '').trim().isEmpty ? 'اكتب المحتوى' : null),
                    TextFormField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        maxLength: 11,
                        decoration: const InputDecoration(
                            labelText: 'رقم واتساب (اختياري)'),
                        validator: (v) {
                          final p = (v ?? '').trim();
                          if (p.isEmpty) return null;
                          if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(p)) {
                            return 'رقم غير صحيح';
                          }
                          if (!consent) return 'وافق على نشر الرقم أو احذفه';
                          return null;
                        }),
                    CheckboxListTile(
                        value: consent,
                        onChanged: (v) => setState(() => consent = v ?? false),
                        title: const Text('أوافق على نشر رقمي للعامة للتواصل')),
                  ],
                ))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                Navigator.pop(context, <String, String>{
                  'name': name.text.trim(),
                  'text': text.text.trim(),
                  if (!widget.comment) 'category': category,
                  if (consent && phone.text.trim().isNotEmpty)
                    'contactPhone': phone.text.trim(),
                });
              },
              child: const Text('إرسال للمراجعة')),
        ],
      );
}
