import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';

class DraftPage extends StatefulWidget {
  const DraftPage({super.key});
  @override
  State<DraftPage> createState() => _DraftPageState();
}
class _DraftPageState extends State<DraftPage> {
  final form = GlobalKey<FormState>();
  final fields = <String, TextEditingController>{};
  final photos = <String>[];
  final amenities = <String>{};
  final picker = ImagePicker();
  int step = 0;
  bool busy = false, consent = false;
  String role = 'مالك', audience = 'طلاب', type = 'غرفة مشتركة';
  final titles = ['بيانات المعلن','تفاصيل العقار','صور العقار','الأسعار والمميزات','معاينة وإرسال'];
  TextEditingController ctrl(String key) => fields.putIfAbsent(key, () => TextEditingController());
  String val(String key) => ctrl(key).text.trim();
  @override
  void dispose() { for (final c in fields.values) { c.dispose(); } super.dispose(); }
  void message(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Widget field(String key, String label, {bool number = false, bool optional = false, int max = 150, int limit = 1000000}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(controller: ctrl(key), maxLength: max, keyboardType: number ? TextInputType.number : key == 'phone' ? TextInputType.phone : TextInputType.text, decoration: InputDecoration(labelText: label, counterText: ''), validator: (raw) {
      final v = raw?.trim() ?? '';
      if (v.isEmpty) return optional ? null : 'هذا الحقل مطلوب';
      if (key == 'phone' && !RegExp(r'^01[0125][0-9]{8}$').hasMatch(v)) return 'رقم هاتف غير صحيح';
      if (number) { final n = int.tryParse(v); if (n == null || n < (optional ? 0 : 1) || n > limit) return 'أدخل رقمًا صحيحًا'; }
      return null;
    }),
  );
  Widget choice(String label, String value, List<String> items, ValueChanged<String> change) => Padding(padding: const EdgeInsets.only(bottom: 12), child: DropdownButtonFormField<String>(value: value, decoration: InputDecoration(labelText: label), items: items.map((e) => DropdownMenuItem(value:e, child:Text(e))).toList(), onChanged: (v) { if(v != null) setState(() => change(v)); }));
  Future<void> pick(ImageSource source) async {
    if (busy || photos.length >= 6) return;
    setState(() => busy = true);
    try {
      final image = await picker.pickImage(source: source, maxWidth: 900, maxHeight: 900, imageQuality: 60);
      if (image == null || !mounted) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 180000) { message('الصورة كبيرة، اختر صورة أصغر'); return; }
      setState(() => photos.add(base64Encode(bytes)));
    } catch (_) { if(mounted) message('تعذر اختيار الصورة'); }
    finally { if(mounted) setState(() => busy = false); }
  }
  Future<void> next() async {
    if (busy || !(form.currentState?.validate() ?? false)) return;
    if (step == 2 && photos.length < 3) { message('أضف 3 صور على الأقل'); return; }
    if (step < 4) { setState(() => step++); return; }
    if (!consent) { message('وافق على إرسال البيانات للمراجعة'); return; }
    setState(() => busy = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || !user.emailVerified) { message('سجل الدخول وأكد بريدك الإلكتروني أولاً'); return; }
      final db = FirebaseDatabase.instanceFor(app: Firebase.app(), databaseURL: 'https://sakany-2341e-default-rtdb.firebaseio.com/');
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || !user.emailVerified) { message('سجل الدخول بحساب معلن مؤكد أولاً'); return; }
      await db.ref('pendingProperties').push().set({
        'ownerUid': user.uid, 'ownerUid': user.uid, 'title': val('title'), 'area': val('area'), 'address': val('address'), 'description': val('description'),
        'governorate': 'قنا', 'publisherName': val('name'), 'phone': val('phone'), 'role': role,
        if (role == 'سمسار' && val('office').isNotEmpty) 'office': val('office'),
        'audience': audience, 'type': type, 'rooms': int.parse(val('rooms')), 'beds': int.parse(val('beds')),
        'price': int.parse(val('price')), 'deposit': int.tryParse(val('deposit')) ?? 0,
        'commission': role == 'سمسار' ? int.tryParse(val('commission')) ?? 0 : 0,
        'photos': photos, if (amenities.isNotEmpty) 'amenities': amenities.toList(),
        'status': 'pending', 'identityStatus': 'unverified', 'createdAt': ServerValue.timestamp,
      });
      if (!mounted) return;
      message('تم إرسال الإعلان للمراجعة، الهوية غير موثقة');
      Navigator.pop(context);
    } catch (_) { if(mounted) message('تعذر إرسال الإعلان، حاول مرة أخرى'); }
    finally { if(mounted) setState(() => busy = false); }
  }
  List<Widget> content() {
    switch(step) {
      case 0: return [choice('نوع المعلن',role,['مالك','سمسار'],(v)=>role=v),field('name','الاسم بالكامل'),field('phone','رقم الهاتف',max:11),if(role=='سمسار') field('office','اسم المكتب (اختياري)',optional:true)];
      case 1: return [const ListTile(title: Text('المحافظة: قنا')),field('title','عنوان الإعلان'),field('area','المنطقة'),field('address','العنوان بالتفصيل'),choice('الفئة',audience,['طلاب','طالبات','موظفين','موظفات'],(v)=>audience=v),choice('نوع السكن',type,['غرفة مشتركة','غرفة خاصة','شقة كاملة','استوديو'],(v)=>type=v),field('rooms','عدد الغرف',number:true,limit:100),field('beds','عدد الأسرة',number:true,limit:100),field('description','وصف العقار',max:1000)];
      case 2: return [Text('صور العقار: ${photos.length}/6 — الصورة الأولى هي الغلاف'),const SizedBox(height:12),Wrap(spacing:8,runSpacing:8,children:[for(int i=0;i<photos.length;i++) SizedBox(width:145,child:Column(children:[Image.memory(base64Decode(photos[i]),height:100,width:145,fit:BoxFit.cover),Row(mainAxisAlignment:MainAxisAlignment.center,children:[IconButton(tooltip:'تعيين غلاف',onPressed:busy?null:()=>setState(() { final p=photos.removeAt(i); photos.insert(0,p); }),icon:Icon(i==0?Icons.star:Icons.star_border,color:burgundy)),IconButton(tooltip:'حذف',onPressed:busy?null:()=>setState(()=>photos.removeAt(i)),icon:const Icon(Icons.delete_outline))])]))]),OutlinedButton.icon(onPressed:busy||photos.length>=6?null:()=>pick(ImageSource.camera),icon:const Icon(Icons.camera_alt),label:const Text('تصوير غرفة')),OutlinedButton.icon(onPressed:busy||photos.length>=6?null:()=>pick(ImageSource.gallery),icon:const Icon(Icons.photo_library),label:const Text('اختيار من المعرض'))];
      case 3: return [field('price','الإيجار الشهري',number:true),field('deposit','التأمين',number:true,optional:true),if(role=='سمسار') field('commission','عمولة السمسار بالجنيه',number:true,optional:true),for(final a in ['إنترنت','تكييف','مفروش','مياه','كهرباء','غاز','مطبخ','غسالة']) CheckboxListTile(title:Text(a),value:amenities.contains(a),onChanged:(v)=>setState(() {if(v==true){amenities.add(a);}else{amenities.remove(a);}}))];
      default: return [if(photos.isNotEmpty) Image.memory(base64Decode(photos.first),height:180,fit:BoxFit.cover),Text(val('title'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),Text('${val('area')} • $audience • $type'),Text('${val('price')} جنيه شهريًا'),Text('المعلن: $role — ${val('name')}'),Text('عدد الصور: ${photos.length}'),const Text('الهوية غير موثقة. لا ترسل صور البطاقة ضمن صور العقار. سيتم مراجعة الإعلان قبل النشر.'),CheckboxListTile(value:consent,onChanged:(v)=>setState(()=>consent=v??false),title:const Text('أوافق على إرسال بيانات الإعلان ورقم التواصل للمراجعة'))];
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar:AppBar(title:const Text('أضف عقارك')),body:SafeArea(child:Column(children:[Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('الخطوة ${step+1} من 5',style:const TextStyle(color:burgundy)),const SizedBox(height:8),LinearProgressIndicator(value:(step+1)/5),const SizedBox(height:12),Text(titles[step],style:const TextStyle(fontSize:24,fontWeight:FontWeight.bold))])),Expanded(child:Form(key:form,child:ListView(key:ValueKey(step),padding:const EdgeInsets.all(16),children:content()))),Padding(padding:const EdgeInsets.all(16),child:Row(children:[if(step>0) OutlinedButton(onPressed:busy?null:()=>setState(()=>step--),child:const Text('السابق')),const SizedBox(width:12),Expanded(child:FilledButton(onPressed:busy?null:next,child:Text(busy?'جاري التنفيذ...':step==4?'إرسال للمراجعة':'التالي')))]))])));
}
