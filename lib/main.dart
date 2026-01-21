import 'package:flutter/material.dart';
import 'views/login_view.dart'; // Garanta que está chamando o Login

void main() {
  runApp(
    MaterialApp(
      title: 'BioHearth System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF10B981),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const LoginView(),
    ),
  );
}
