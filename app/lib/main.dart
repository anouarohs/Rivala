import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    const ProviderScope(
      child: RivalaApp(),
    ),
  );
}

class RivalaApp extends StatelessWidget {
  const RivalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rivala',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF14E7B8),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050E12),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'RIVALA',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF14E7B8),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Le foot, en live, entre rivaux.',
              style: TextStyle(
                fontSize: 17,
                color: const Color(0xFFE6EAEE),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Bootstrap S0 — Coming Soon',
              style: TextStyle(
                fontSize: 13,
                color: const Color(0xFF8B95A1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
