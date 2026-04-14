import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.cloud, size: 72),
                const SizedBox(height: 16),
                Text(
                  'SkyCast',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Flutter Edition',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                const Text(
                  'A Flutter remake of the original React SkyCast weather app, built for CSCI 322.',
                ),
                const SizedBox(height: 8),
                const Text(
                  'Best viewed on desktop.',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                _row(Icons.api, 'Weather API', 'Open-Meteo (free, no key needed)'),
                _row(Icons.storage, 'Database', 'Firebase Firestore'),
                _row(Icons.lock, 'Auth', 'Firebase Anonymous Auth'),
                _row(Icons.person, 'Author', 'Leo Denver Petersen'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(value),
            ],
          ),
        ],
      ),
    );
  }
}