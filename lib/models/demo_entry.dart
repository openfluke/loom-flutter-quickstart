class DemoResult {
  DemoResult({
    required this.ok,
    required this.lines,
    this.elapsed,
  });

  final bool ok;
  final List<String> lines;
  final Duration? elapsed;
}

class DemoEntry {
  DemoEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.run,
    this.slow = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final Future<DemoResult> Function() run;
  final bool slow;
}
