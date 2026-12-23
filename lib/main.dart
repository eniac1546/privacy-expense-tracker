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
      theme: ThemeData(colorSchemeSeed: const Color(0xff106455)),
      home: const Dashboard(),
    );
  }
}
