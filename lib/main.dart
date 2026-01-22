import 'package:flutter/material.dart';
import 'views/login_view.dart';
import 'services/mock_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final service = MockService();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BIOHEARTH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFD4AF37),
      ),
      home: const LoginView(),
    );
  }
}
