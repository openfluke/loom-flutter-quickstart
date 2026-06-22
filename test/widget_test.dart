import 'package:flutter_test/flutter_test.dart';
import 'package:loom_flutter_quickstart/main.dart';

void main() {
  testWidgets('home screen loads', (tester) async {
    await tester.pumpWidget(const LoomShowcaseApp());
    expect(find.text('Loom showcase'), findsOneWidget);
  });
}
