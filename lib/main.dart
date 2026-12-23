import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/dashboard/dashboard.dart';

void main() => runApp(const ProviderScope(child: Pocket()));

class Pocket extends StatelessWidget {
  const Pocket({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocket',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xff041016),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff30ed82),
          brightness: Brightness.dark,
          primary: const Color(0xff30ed82),
          surface: const Color(0xff0d1e26),
          onPrimary: const Color(0xff041016),
        ),
      ),
      home: const Dashboard(),
    );
  }
}
