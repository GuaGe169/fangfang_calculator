
import 'package:calculator/views/homepage/homepage.dart';
import 'package:flutter/material.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '急算鸡',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'PingFangSC',
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          primary: Colors.orange.shade400,
          secondary: Colors.orangeAccent,
          surface: const Color(0xFFFFF8F0),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8F0),
      ),
      home: const HomePage(),
    );
  }
}

void main(){
  runApp(const MyApp());
}