import 'package:flutter_test/flutter_test.dart';
import 'package:road_sos/app.dart';

void main() {
  testWidgets('Smoke Test - RoadSosApp builds correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const RoadSosApp());
    expect(find.byType(RoadSosApp), findsOneWidget);
  });
}
