import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/listings/presentation/listings_cubit.dart';
import 'features/splash/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GetStorage.init();
  runApp(const SakanyApp());
}
class SakanyApp extends StatelessWidget {
  const SakanyApp({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FavoritesCubit(),
    child: MaterialApp(debugShowCheckedModeBanner: false, scrollBehavior: const MaterialScrollBehavior().copyWith(physics: const BouncingScrollPhysics()), title: 'سكني', theme: sakanyTheme(), locale: const Locale('ar'), supportedLocales: const [Locale('ar')], localizationsDelegates: GlobalMaterialLocalizations.delegates, home: const SplashPage()),
  );
}
