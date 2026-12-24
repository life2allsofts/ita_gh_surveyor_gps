import 'package:flutter_test/flutter_test.dart';
import 'package:ita_gh_surveyor_gps/app/app.dart';

void main() {
  testWidgets('app opens the converter and control points navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Converter'), findsOneWidget);
    expect(find.text('Control Points'), findsOneWidget);
  });
}
