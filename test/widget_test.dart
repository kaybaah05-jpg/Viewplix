// Basic Flutter widget test for Viewplix app.

import 'package:flutter_test/flutter_test.dart';
import 'package:personalinfo/personalinfo.dart';

void main() {
  testWidgets('Viewplix app loads and shows splash content', (WidgetTester tester) async {
    await tester.pumpWidget(const ViewplixApp());
    await tester.pump(const Duration(milliseconds: 500));

    // Splash shows tagline
    expect(find.text('Stream what you love'), findsOneWidget);
  });
}
