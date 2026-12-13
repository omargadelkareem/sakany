import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/theme/app_theme.dart';
import 'publisher_form.dart';

class AdvertiserPage extends StatefulWidget {
  const AdvertiserPage({super.key});
  @override
  State<AdvertiserPage> createState() => _AdvertiserPageState();
}
class _AdvertiserPageState extends State<AdvertiserPage> {
  final phone = TextEditingController(), password = TextEditingController(), name = TextEditingController();
  String role = 'مالك';
  final storage = GetStorage();
  String get loginId => '${phone.text.trim()}@accounts.sakany.invalid';
  final auth = FirebaseAuth.instance;
  bool busy = false, register = false;
  String error = '';
  @override
  void dispose() { phone.dispose(); name.dispose(); password.dispose(); super.dispose(); }
  Future<void> action(Future<void> Function() work) async {
    if (busy) return;
    setState(() { busy = true; error = ''; });
    try { await work(); }
    on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = switch(e.code) {
        'invalid-email' => 'رقم الهاتف غير صحيح',
        'email-already-in-use' => 'رقم الهاتف مسجل بالفعل',
        'weak-password' => 'اختر كلمة مرور أقوى',
        'too-many-requests' => 'حاول مرة أخرى لاحقًا',
        _ => 'تعذر إتمام العملية. تحقق من البيانات وحاول مرة أخرى',
      });
    } catch (_) { if (mounted) setState(() => error = 'تعذر إتمام العملية'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  void notice(String text) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text))); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('حساب المعلن')), body: SafeArea(child: StreamBuilder<User?>(
    stream: auth.userChanges(),
    builder: (context, snapshot) {
      final user = auth.currentUser;
      return ListView(padding: const EdgeInsets.all(20), children: [
        const Icon(Icons.home_work_outlined, color: burgundy, size: 64),
        const SizedBox(height: 12),
        Text(user == null ? (register ? 'إنشاء حساب معلن' : 'تسجيل دخول المعلن') : 'إدارة إعلاناتي', textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        if (error.isNotEmpty) Text(error, style: const TextStyle(color: Colors.red)),
        if (user == null) ...[
          if (register) ...[
          TextField(controller: name, maxLength: 150, decoration: const InputDecoration(labelText: 'الاسم بالكامل')),
          DropdownButtonFormField<String>(value: role, items: const [DropdownMenuItem(value: 'مالك', child: Text('مالك عقار')), DropdownMenuItem(value: 'سمسار', child: Text('سمسار'))], onChanged: (v) { if (v != null) setState(() => role = v); }, decoration: const InputDecoration(labelText: 'صفة المعلن')),
          ],
          TextField(controller: phone, keyboardType: TextInputType.phone, maxLength: 11, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
          const SizedBox(height: 12),
          TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور')),
          const SizedBox(height: 16),
          FilledButton(onPressed: busy ? null : () => action(() async {
            if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(phone.text.trim()) || password.text.length < 6 || (register && name.text.trim().isEmpty)) {
              notice('أدخل البيانات المطلوبة ورقم هاتف صحيح وكلمة مرور من 6 أحرف على الأقل');
              return;
            }
            if (register) {
              final result = await auth.createUserWithEmailAndPassword(email: loginId, password: password.text);
              await FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: 'https://sakany-2341e-default-rtdb.firebaseio.com/').ref('advertisers/${result.user!.uid}').set({'name': name.text.trim(), 'phone': phone.text.trim(), 'role': role});
            } else {
              await auth.signInWithEmailAndPassword(email: loginId, password: password.text);
            }
            await storage.write('advertiserPhone', phone.text.trim());
            password.clear();
          }), child: Text(busy ? 'جاري التنفيذ...' : register ? 'إنشاء حساب' : 'تسجيل الدخول')),
          TextButton(onPressed: busy ? null : () => setState(() { register = !register; error = ''; }), child: Text(register ? 'لدي حساب بالفعل' : 'إنشاء حساب جديد')),
        ] else ...[
          Text(user.email?.split('@').first ?? '', textAlign: TextAlign.center),
            FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DraftPage())), icon: const Icon(Icons.add), label: const Text('إضافة إعلان جديد')),
            const SizedBox(height: 20),
            _OwnListings(uid: user.uid, path: 'pendingProperties', title: 'قيد المراجعة'),
            _OwnListings(uid: user.uid, path: 'reviewedProperties', title: 'الإعلانات التي تمت مراجعتها'),
          OutlinedButton(onPressed: busy ? null : () => action(() async { await auth.signOut(); await storage.remove('advertiserPhone'); }), child: const Text('تسجيل الخروج')),
        ],
      ]);
    },
  )));
}
class _OwnListings extends StatefulWidget {
  final String uid, path, title;
  const _OwnListings({required this.uid, required this.path, required this.title});
  @override
  State<_OwnListings> createState() => _OwnListingsState();
}
class _OwnListingsState extends State<_OwnListings> {
  late final stream = FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: 'https://sakany-2341e-default-rtdb.firebaseio.com/').ref(widget.path).orderByChild('ownerUid').equalTo(widget.uid).onValue;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    StreamBuilder<DatabaseEvent>(stream: stream, builder: (context, snapshot) {
      if (snapshot.hasError) return const Text('تعذر تحميل الإعلانات');
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final items = snapshot.data!.snapshot.children.toList();
      if (items.isEmpty) return const Padding(padding: EdgeInsets.all(12), child: Text('لا توجد إعلانات'));
      return Column(children: items.map((e) {
        final p = e.value as Map;
        return Card(child: ListTile(leading: const Icon(Icons.apartment, color: burgundy), title: Text(p['title']?.toString() ?? ''), subtitle: Text('${p['area'] ?? ''} • ${p['price'] ?? ''} جنيه')));
      }).toList());
    }),
    const SizedBox(height: 16),
  ]);
}
