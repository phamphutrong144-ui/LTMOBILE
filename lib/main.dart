import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/container_dimension_controller.dart';
import 'pages/page1.dart';
import 'pages/page2.dart';
import 'pages/page3.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ContainerDimensionController(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Bài thực hành 3',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const Page1(),
          '/second': (context) => const Page2(),
          '/third': (context) => const Page3(),
        },
      ),
    );
  }
}