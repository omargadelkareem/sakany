import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/theme/app_theme.dart';
import 'publisher_form.dart';

class PublisherAccountPage extends StatefulWidget {
  const PublisherAccountPage({super.key});
  @override
  State<PublisherAccountPage> createState() => _PublisherAccountPageState();
}
class _PublisherAccountPageState extends State<PublisherAccountPage> {
  final auth = FirebaseAuth.instance;
  final db = FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: 'https://sakany-2341e-default-rtdb.firebaseio.com/');
  final email = TextEditingController(), password = TextEditingController(), name = TextEditingController(), phone = TextEditingController();
  bool register = false, busy = false;
  String role = 'مالك';
  @override
  void dispose() { email.dispose(); password.dispose(); name.dispose(); phone.dispose(); super.dispose(); }
  void notice(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try { await action(); } on FirebaseAuthException catch (e) {
      notice(e.code == 'email-already-in-use' ? 'البريد مستخدم بالفعل' : e.code == 'weak-password' ? 'اختر كلمة مرور أقوى' : 'تعذر إتمام العملية، تحقق من البيانات وحاول مجددًا');
    } catch (_) { notice('تعذر إتمام العملية، حاول مجددًا'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  Widget field(TextEditingController c, String label, {bool secret = false, TextInputType? keyboard}) => Padding(padding: const EdgeInsets.only(bottom: 14), child: TextField(controller: c, obscureText: secret, keyboardType: keyboard, decoration: InputDecoration(labelText: label)));
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('حساب المعلن')), body: StreamBuilder<User?>(stream: auth.userChanges(), builder: (context, state) {
    final user = state.data;
    if (state.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
    if (user == null) return ListView(padding: const EdgeInsets.all(24), children: [
      const Icon(Icons.apartment, size: 72, color: burgundy),
      Text(register ? 'إنشاء حساب معلن' : 'مرحبًا بك', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const Text('أدر عقاراتك وإعلاناتك من مكان واحد'), const SizedBox(height: 24),
      field(email, 'البريد الإلكتروني', keyboard: TextInputType.emailAddress), field(password, 'كلمة المرور', secret: true),
      FilledButton(onPressed: busy ? null : () => run(() async {
        if (register) { final result = await auth.createUserWithEmailAndPassword(email: email.text.trim(), password: password.text); await result.user!.sendEmailVerification(); }
        else { await auth.signInWithEmailAndPassword(email: email.text.trim(), password: password.text); }
      }), child: Text(register ? 'إنشاء حساب' : 'تسجيل الدخول')),
      TextButton(onPressed: busy ? null : () => setState(() => register = !register), child: Text(register ? 'لدي حساب بالفعل' : 'إنشاء حساب جديد')),
      TextButton(onPressed: busy ? null : () => run(() async { await auth.sendPasswordResetEmail(email: email.text.trim()); notice('تحقق من بريدك الإلكتروني'); }), child: const Text('نسيت كلمة المرور؟')),
    ]);
    if (!user.emailVerified) return ListView(padding: const EdgeInsets.all(24), children: [
      const Icon(Icons.mark_email_unread_outlined, size: 72, color: burgundy), const Text('أكد بريدك الإلكتروني ثم تابع'),
      FilledButton(onPressed: busy ? null : () => run(() async { await user.reload(); await auth.currentUser?.getIdToken(true); }), child: const Text('تم التأكيد، متابعة')),
      TextButton(onPressed: busy ? null : () => run(() async { await user.sendEmailVerification(); notice('تم إرسال رسالة التأكيد'); }), child: const Text('إعادة إرسال الرابط')),
      TextButton(onPressed: busy ? null : () => run(auth.signOut), child: const Text('تسجيل الخروج')),
    ]);
    return StreamBuilder<DatabaseEvent>(stream: db.ref('publisherAccounts/${user.uid}').onValue, builder: (context, profile) {
      if (profile.hasError) return const Center(child: Text('تعذر تحميل الحساب'));
      if (!profile.hasData) return const Center(child: CircularProgressIndicator());
      if (!profile.data!.snapshot.exists) return ListView(padding: const EdgeInsets.all(24), children: [
        const Text('أكمل بيانات المعلن', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        field(name, 'الاسم بالكامل'), field(phone, 'رقم الهاتف', keyboard: TextInputType.phone),
        DropdownButton<String>(value: role, items: ['مالك','سمسار'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) setState(() => role = v); }),
        FilledButton(onPressed: busy ? null : () => run(() async {
          if (name.text.trim().isEmpty || name.text.trim().length > 150 || !RegExp(r'^01[0125][0-9]{8}$').hasMatch(phone.text.trim())) { notice('أدخل الاسم ورقم الهاتف الصحيح'); return; }
          await db.ref('publisherAccounts/${user.uid}').set({'name': name.text.trim(), 'phone': phone.text.trim(), 'role': role});
        }), child: const Text('حفظ البيانات')),
        TextButton(onPressed: busy ? null : () => run(auth.signOut), child: const Text('تسجيل الخروج')),
      ]);
      final p = profile.data!.snapshot.value as Map;
      return ListView(padding: const EdgeInsets.all(18), children: [
        Card(child: ListTile(leading: const Icon(Icons.person, color: burgundy), title: Text('${p['name']}'), subtitle: Text('${p['role']} • بريد مؤكد'))),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DraftPage())), icon: const Icon(Icons.add_home), label: const Text('إضافة عقار')),
        for (final entry in {'pendingProperties':'قيد المراجعة','reviewedProperties':'الإعلانات التي تمت مراجعتها','hiddenProperties':'الإعلانات المخفية'}.entries) ...[
          const SizedBox(height: 20), Text(entry.value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          StreamBuilder<DatabaseEvent>(stream: db.ref(entry.key).orderByChild('ownerUid').equalTo(user.uid).onValue, builder: (context, snap) {
            if (snap.hasError) return const Text('تعذر تحميل الإعلانات');
            if (!snap.hasData) return const LinearProgressIndicator();
            final rows = snap.data!.snapshot.children.toList();
            if (rows.isEmpty) return const Text('لا توجد إعلانات');
            return Column(children: rows.map((row) { final v = row.value as Map; return Card(child: ListTile(title: Text('${v['title']}'), subtitle: Text('${v['area']} • ${v['price']} جنيه'))); }).toList());
          }),
        ],
        TextButton(onPressed: busy ? null : () => run(auth.signOut), child: const Text('تسجيل الخروج')),
      ]);
    });
  }));
}
