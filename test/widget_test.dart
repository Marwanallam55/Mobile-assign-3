import 'package:flutter_test/flutter_test.dart';

import 'package:subway_order_planner/main.dart';

void main() {
  testWidgets('Home screen shows the app name',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SubwayOrderApp());

    expect(find.text('Subway Order Planner'), findsOneWidget);
  });
}
