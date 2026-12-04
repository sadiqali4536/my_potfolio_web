import 'package:code_way/MVVM/pages/home.dart';
import 'package:code_way/admin/auth/admin_gate.dart';
import 'package:code_way/core/utils/url_strategy.dart';
import 'package:code_way/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyPortfolioApp());
}

class MyPortfolioApp extends StatelessWidget {
  const MyPortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sadiqali N.M | Flutter Developer',
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final name = settings.name ?? '/';
        if (name == '/admin' || name.startsWith('/admin/')) {
          return MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/admin'),
            builder: (_) => const AdminGate(),
          );
        }
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/'),
          builder: (_) => const HomePage(),
        );
      },
    );
  }
}
