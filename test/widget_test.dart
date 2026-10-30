import 'package:flutter_test/flutter_test.dart';
import 'package:smart_classroom_assessment/main.dart';

void main() {
  testWidgets('Smart Classroom app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartClassroomApp());
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(SmartClassroomApp), findsOneWidget);
  });
}
