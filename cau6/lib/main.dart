// lib/main.dart
import 'package:flutter/material.dart';
import 'views/gallery_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(
    title: 'Gallery - Bài 6',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
      useMaterial3: true,
    ),
    home: const GalleryScreen(),
  ));
}
