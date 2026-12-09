import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../home/home_page.dart';
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}
class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(pageBuilder: (_, __, ___) => const HomePage(), transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child)));
    });
  }
  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor: burgundy, body: SafeArea(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)), child: const Icon(Icons.home_work_rounded, color: burgundy, size: 72)),
    const SizedBox(height: 20),
    const Text('سكني', style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w700)),
    const Text('SAKANY', style: TextStyle(color: Colors.white, letterSpacing: 5, fontSize: 18)),
    const SizedBox(height: 16),
    const Text('سكنك الجديد أقرب مما تتخيل', style: TextStyle(color: Colors.white70, fontSize: 16)),
  ]))));
}
