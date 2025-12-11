import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart'; // Get importu
import 'firebase_options.dart';
import 'screens/products_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp( // MaterialApp -> GetMaterialApp
      title: 'Ürün Yönetim Sistemi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5CA4EA),
          primary: const Color(0xFF5CA4EA),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF0F6FF),
      ),
      home: ProductsScreen(),
    );
  }
}