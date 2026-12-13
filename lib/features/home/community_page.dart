import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'booking_page.dart';

const Color _communityBurgundy = Color(0xff800020);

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
              ? 'communityPosts'
              : 'communityComments/$postId')
          .push()
          .set({...result, if (result.containsKey('budget')) 'budget': int.parse(result['budget']!), 'createdAt': ServerValue.timestamp});
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تم النشر بنجاح')));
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
        foregroundColor: _communityBurgundy,
        child: Text(n.isEmpty ? '؟' : n.characters.first));
  }

  void comments(String id) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CommentSheet(postId: id, contact: contact, avatar: (p) => avatar(p, radius: 18)),
    );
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
                                    color: _communityBurgundy)),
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
                                            backgroundColor: _communityBurgundy,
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
                                                            : _communityBurgundy)),
                                                selectedColor: _communityBurgundy,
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
                              const Icon(Icons.groups_outlined, color: _communityBurgundy)
                            ]),
                            const SizedBox(height: 12),
                            Text('${p['category']}',
                                style: const TextStyle(
                                    color: _communityBurgundy,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text('${p['text']}',
                                style:
                                    const TextStyle(fontSize: 16, height: 1.6)),
                            if (p['budget'] is num) ...[
                              const SizedBox(height: 12),
                              Wrap(spacing: 8, runSpacing: 6, children: [
                                Chip(label: Text('${p['area']}')),
                                Chip(label: Text('${p['budget']} جنيه / شهر')),
                                Chip(label: Text('${p['audience']}')),
                                Chip(label: Text('${p['type']}')),
                              ]),
                              OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => _MatchingHomes(request: p))), icon: const Icon(Icons.search), label: const Text('العقارات المناسبة')),
                            ],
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
  final area = TextEditingController();
  final budget = TextEditingController();
  String audience = 'طلاب', type = 'غرفة خاصة';
  final form = GlobalKey<FormState>();
  bool consent = false;
  late String category = widget.categories.first;
  @override
  void dispose() {
    name.dispose();
    text.dispose();
    phone.dispose();
    area.dispose();
    budget.dispose();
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
                    const Text('الاسم والمحتوى سيظهران للعامة مباشرة.'),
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
                    if (!widget.comment && category != 'استفسارات') ...[
                      TextFormField(controller: area, maxLength: 100, decoration: const InputDecoration(labelText: 'المنطقة المطلوبة'), validator: (v) => (v ?? '').trim().isEmpty ? 'حدد المنطقة' : null),
                      TextFormField(controller: budget, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'أقصى ميزانية شهرية بالجنيه'), validator: (v) { final n = int.tryParse(v ?? ''); return n == null || n <= 0 || n > 1000000 ? 'حدد ميزانية صحيحة' : null; }),
                      DropdownButton<String>(value: audience, items: ['طلاب','طالبات','موظفين','موظفات'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) setState(() => audience = v); }),
                      DropdownButton<String>(value: type, items: ['غرفة خاصة','غرفة مشتركة','شقة كاملة','استوديو'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) setState(() => type = v); }),
                    ],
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
                  if (!widget.comment && category != 'استفسارات') ...{'area': area.text.trim(), 'budget': budget.text.trim(), 'audience': audience, 'type': type},
                  if (consent && phone.text.trim().isNotEmpty)
                    'contactPhone': phone.text.trim(),
                });
              },
              child: const Text('نشر')),
        ],
      );
}

class _CommentSheet extends StatefulWidget {
  final String postId;
  final Widget Function(Map) contact, avatar;
  const _CommentSheet({required this.postId, required this.contact, required this.avatar});
  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  static String displayName = '';
  static String contactPhone = '';
  final input = TextEditingController();
  final focus = FocusNode();
  late final stream = sakanyDb.ref('communityComments/${widget.postId}').limitToLast(100).onValue;
  bool sending = false;
  @override
  void dispose() {
    input.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<bool> profile() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _CommentProfile(name: displayName, phone: contactPhone),
    );
    if (result == null || !mounted) return false;
    setState(() {
      displayName = result['name']!;
      contactPhone = result['phone']!;
    });
    return true;
  }

  Future<void> send() async {
    final value = input.text.trim();
    if (sending || value.isEmpty || value.length > 1000) return;
    setState(() => sending = true);
    try {
      if (displayName.isEmpty && !await profile()) return;
      if (!mounted) return;
      final data = <String, String>{
        'name': displayName,
        'text': value,
        if (contactPhone.isNotEmpty) 'contactPhone': contactPhone,
      };
      await sakanyDb.ref('communityComments/${widget.postId}').push().set({...data, 'createdAt': ServerValue.timestamp});
      if (!mounted) return;
      setState(() {
        if (input.text.trim() == value) input.clear();
      });
      focus.requestFocus();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال التعليق، حاول مرة أخرى')));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Widget bubble(Map p, {bool pending = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      widget.avatar(p),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xfff2f3f5), borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${p['name']}', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('${p['text']}', style: const TextStyle(height: 1.5)),
        ])),
        if (pending) const Text('في انتظار المراجعة', style: TextStyle(color: Colors.grey, fontSize: 12)) else widget.contact(p),
      ])),
    ]),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: FractionallySizedBox(heightFactor: .88, child: SafeArea(top: false, child: Column(children: [
      Row(children: [
        IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
        const Expanded(child: Text('التعليقات', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        IconButton(onPressed: sending ? null : () async { await profile(); }, icon: const Icon(Icons.person_outline), tooltip: 'بيانات المشاركة'),
      ]),
      const Divider(height: 1),
      Expanded(child: StreamBuilder<DatabaseEvent>(stream: stream, builder: (_, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('تعذر تحميل التعليقات'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final items = snapshot.data!.snapshot.children.where((e) => e.value is Map).map((e) => e.value as Map).toList();
        if (items.isEmpty) return const Center(child: Text('كن أول من يشارك بتعليق'));
        return ListView.builder(itemCount: items.length, itemBuilder: (_, i) => bubble(items[i]));
      })),
      const Divider(height: 1),
      Padding(padding: const EdgeInsets.all(12), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: TextField(controller: input, focusNode: focus, minLines: 1, maxLines: 4, maxLength: 1000, decoration: InputDecoration(counterText: '', hintText: 'اكتب تعليقك...', filled: true, fillColor: const Color(0xfff2f3f5), border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none)))),
        IconButton(onPressed: sending ? null : send, icon: sending ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_rounded, color: _communityBurgundy), tooltip: 'إرسال'),
      ])),
    ]))),
  );
}

class _CommentProfile extends StatefulWidget {
  final String name, phone;
  const _CommentProfile({required this.name, required this.phone});
  @override
  State<_CommentProfile> createState() => _CommentProfileState();
}

class _CommentProfileState extends State<_CommentProfile> {
  late final name = TextEditingController(text: widget.name);
  late final phone = TextEditingController(text: widget.phone);
  final form = GlobalKey<FormState>();
  bool consent = false;
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('بيانات المشاركة'),
    content: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('اكتب اسمك مرة واحدة خلال جلسة التطبيق. الاسم يظهر للعامة.'),
      TextFormField(controller: name, maxLength: 80, decoration: const InputDecoration(labelText: 'اسم العرض'), validator: (v) => (v ?? '').trim().isEmpty ? 'اكتب اسمك' : null),
      TextFormField(controller: phone, maxLength: 11, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'واتساب (اختياري)'), validator: (v) {
        final p = (v ?? '').trim();
        if (p.isEmpty) return null;
        if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(p)) return 'رقم غير صحيح';
        return consent ? null : 'وافق على نشر الرقم أو احذفه';
      }),
      CheckboxListTile(value: consent, onChanged: (v) => setState(() => consent = v ?? false), title: const Text('أوافق على ظهور رقمي للعامة في التعليقات')),
    ]))),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
      FilledButton(onPressed: () {
        if (form.currentState!.validate()) Navigator.pop(context, {'name': name.text.trim(), 'phone': consent ? phone.text.trim() : ''});
      }, child: const Text('حفظ')),
    ],
  );
}

class _MatchingHomes extends StatelessWidget {
  final Map request;
  const _MatchingHomes({required this.request});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('العقارات المناسبة')),
    body: StreamBuilder<DatabaseEvent>(
      stream: sakanyDb.ref('publicProperties').onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('تعذر تحميل العقارات'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final matches = snapshot.data!.snapshot.children.where((e) {
          final p = e.value;
          return p is Map && p['price'] is num && request['budget'] is num && p['price'] <= request['budget'] && p['audience'] == request['audience'] && p['type'] == request['type'] && (p['area']?.toString() ?? '').contains(request['area']?.toString() ?? '');
        }).toList();
        if (matches.isEmpty) return const Center(child: Text('لا توجد عقارات مطابقة حاليا'));
        return ListView.builder(itemCount: matches.length, itemBuilder: (_, i) {
          final p = matches[i].value as Map;
          return Card(child: ListTile(title: Text('${p['title']}'), subtitle: Text('${p['area']} · ${p['price']} جنيه / شهر'), trailing: const Icon(Icons.home_outlined)));
        });
      },
    ),
  );
}
