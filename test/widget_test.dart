import 'package:flutter_test/flutter_test.dart';
import 'package:seriestracker/main.dart';

void main() {
  testWidgets('App launches without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const SeriesTrackerApp());
    expect(find.text('Series Tracker'), findsOneWidget);
  });
}
