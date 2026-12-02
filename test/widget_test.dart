import 'package:flutter_test/flutter_test.dart';

import 'package:subway_order_planner/main.dart';

void main() {
  testWidgets('Home screen shows the app name and main buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SubwayOrderApp());

    expect(find.text('Subway Order Planner'), findsOneWidget);
    expect(find.text('Plan an Order'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Order Plans'), findsOneWidget);
  });
}
