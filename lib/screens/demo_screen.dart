import 'package:flutter/material.dart';

import '../models/demo_entry.dart';

class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key, required this.demo});

  final DemoEntry demo;

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  bool _running = false;
  DemoResult? _result;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() {
      _running = true;
      _result = null;
    });
    final sw = Stopwatch()..start();
    final result = await widget.demo.run();
    sw.stop();
    setState(() {
      _running = false;
      _result = DemoResult(
        ok: result.ok,
        lines: result.lines,
        elapsed: result.elapsed ?? sw.elapsed,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.demo.title),
        actions: [
          IconButton(
            onPressed: _running ? null : _run,
            icon: const Icon(Icons.refresh),
            tooltip: 'Run again',
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.demo.subtitle, style: theme.textTheme.bodyMedium),
                if (widget.demo.slow)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Slow demo — may take a minute.',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.tertiary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_running)
            const LinearProgressIndicator()
          else if (result != null)
            Container(
              color: result.ok
                  ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
                  : theme.colorScheme.errorContainer.withValues(alpha: 0.35),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    result.ok ? Icons.check_circle : Icons.error,
                    color: result.ok
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    result.ok ? 'PASS' : 'FAIL',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (result.elapsed != null)
                    Text(
                      '${result.elapsed!.inMilliseconds} ms',
                      style: theme.textTheme.labelMedium,
                    ),
                ],
              ),
            ),
          Expanded(
            child: _running
                ? const Center(child: Text('Running FFI demo…'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: result?.lines.length ?? 0,
                    itemBuilder: (context, i) {
                      final line = result!.lines[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: SelectableText(
                          line,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            fontFamilyFallback: const ['Courier', 'monospace'],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
