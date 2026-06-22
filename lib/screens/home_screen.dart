import 'package:flutter/material.dart';
import 'package:welvet/welvet.dart';

import '../demos/loom_demos.dart';
import '../models/demo_entry.dart';
import 'demo_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = loomDemoCategories();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loom showcase'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                'welvet $welvetVersion',
                style: theme.textTheme.labelMedium,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'CPU demos via published welvet FFI. Tap any row to run.',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          for (final category in categories) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                category,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ...demosForCategory(category).map((demo) => _DemoTile(demo: demo)),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DemoTile extends StatelessWidget {
  const _DemoTile({required this.demo});

  final DemoEntry demo;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(demo.title),
      subtitle: Text(demo.subtitle),
      trailing: demo.slow
          ? const Icon(Icons.hourglass_top, size: 18)
          : const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DemoScreen(demo: demo),
          ),
        );
      },
    );
  }
}
