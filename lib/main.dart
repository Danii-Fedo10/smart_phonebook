import 'package:flutter/material.dart';
import 'ui/home_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Smart Phonebook',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        home: const HomePage(),
      );
}