import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const GmailManagerApp());

class GmailManagerApp extends StatelessWidget {
  const GmailManagerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Gmail Creator Manager',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff5b63e6)), useMaterial3: true),
    home: const HomePage(),
  );
}

class AccountRecord {
  AccountRecord(this.email, this.status, this.note);
  final String email;
  String status;
  String note;
  Map<String, dynamic> toJson() => {'email': email, 'status': status, 'note': note};
  factory AccountRecord.fromJson(Map<String, dynamic> j) => AccountRecord(j['email'] ?? '', j['status'] ?? 'قيد المتابعة', j['note'] ?? '');
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  final List<AccountRecord> records = [];
  final steps = const [
    'افتح صفحة إنشاء حساب Google الرسمية',
    'أدخل بياناتك الحقيقية واتبع تعليمات Google',
    'أكمل التحقق المطلوب من Google عند ظهوره',
    'فعّل وسائل الاسترداد والحماية بعد إنشاء الحساب',
    'أضف البريد إلى سجل المتابعة داخل التطبيق',
  ];
  final checked = <bool>[];
  @override
  void initState() { super.initState(); checked.addAll(List.filled(5, false)); load(); }
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString('records') ?? '[]';
    final list = (jsonDecode(saved) as List).map((e) => AccountRecord.fromJson(Map<String, dynamic>.from(e))).toList();
    if (mounted) setState(() => records.addAll(list));
  }
  Future<void> save() async { final p = await SharedPreferences.getInstance(); await p.setString('records', jsonEncode(records.map((e) => e.toJson()).toList())); }
  Future<void> addRecord() async {
    final email = TextEditingController(); final note = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('إضافة سجل حساب'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')), TextField(controller: note, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)'))]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ'))],
    ));
    if (ok == true && email.text.trim().isNotEmpty) { setState(() => records.insert(0, AccountRecord(email.text.trim(), 'قيد المتابعة', note.text.trim()))); await save(); }
  }
  Future<void> changeStatus(AccountRecord r) async {
    const choices = ['قيد المتابعة', 'تم الإنشاء', 'تعذّر الإكمال'];
    final s = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: choices.map((c) => ListTile(title: Text(c), onTap: () => Navigator.pop(ctx, c))).toList())));
    if (s != null) { setState(() => r.status = s); await save(); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gmail Creator Manager'), centerTitle: true),
    floatingActionButton: FloatingActionButton.extended(onPressed: addRecord, icon: const Icon(Icons.add), label: const Text('إضافة سجل')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xff5b63e6), Color(0xff232b74)]), borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('لوحة إدارة الحسابات', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('تنظيم السجلات ومتابعة خطوات التسجيل الرسمية', style: TextStyle(color: Colors.white70)), SizedBox(height: 14), Text('لا ينشئ التطبيق حسابات تلقائياً ولا يتجاوز التحقق أو قيود Google.', style: TextStyle(color: Colors.white))])),
      const SizedBox(height: 18),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('قائمة إرشادية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 8), ...List.generate(steps.length, (i) => CheckboxListTile(contentPadding: EdgeInsets.zero, value: checked[i], onChanged: (v) => setState(() => checked[i] = v ?? false), title: Text(steps[i]), controlAffinity: ListTileControlAffinity.leading))]))),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: () => openOfficial(), icon: const Icon(Icons.open_in_new), label: const Text('فتح صفحة Google الرسمية لإنشاء حساب')),
      const SizedBox(height: 20), Text('سجلات الحسابات (${records.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      if (records.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('لا توجد سجلات بعد. استخدم «إضافة سجل» لتسجيل بريد أنشأته بنفسك.', textAlign: TextAlign.center)),
      ...records.map((r) => Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.mail_outline)), title: Text(r.email), subtitle: Text('${r.status}${r.note.isNotEmpty ? '\n${r.note}' : ''}'), isThreeLine: r.note.isNotEmpty, trailing: PopupMenuButton<String>(onSelected: (v) async { if (v == 'status') await changeStatus(r); if (v == 'delete') { setState(() => records.remove(r)); await save(); } }, itemBuilder: (_) => const [PopupMenuItem(value: 'status', child: Text('تغيير الحالة')), PopupMenuItem(value: 'delete', child: Text('حذف السجل'))])))),
      const SizedBox(height: 60),
    ]),
  );
  Future<void> openOfficial() async { final uri = Uri.parse('https://accounts.google.com/signup'); await launchUrl(uri, mode: LaunchMode.externalApplication); }
}
