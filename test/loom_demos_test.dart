import 'package:flutter_test/flutter_test.dart';
import 'package:loom_flutter_quickstart/demos/loom_demos.dart';
import 'package:welvet/loom_ffi.dart';

void main() {
  test('loom loads and status demo passes', () async {
    expect(loomAvailable, isTrue, reason: loomLibLastError);

    final status = loomDemoCatalog.firstWhere((d) => d.id == 'status');
    final result = await status.run();
    expect(result.ok, isTrue, reason: result.lines.join('\n'));
  });

  test('dense forward demo passes', () async {
    if (!loomAvailable) return;

    final demo = loomDemoCatalog.firstWhere((d) => d.id == 'dense-forward');
    final result = await demo.run();
    expect(result.ok, isTrue, reason: result.lines.join('\n'));
  });
}
