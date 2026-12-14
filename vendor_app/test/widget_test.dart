import 'package:flutter_test/flutter_test.dart';


import 'package:vendor_app/main.dart';

void main() {
  testWidgets('Vendor app opens Dashboard successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VendorApp());

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Welcome, Vendor!'), findsOneWidget);
    expect(find.text('Total Shows'), findsOneWidget);
    expect(find.text('Booked Seats'), findsOneWidget);
  });

  testWidgets('Vendor navigation works', (WidgetTester tester) async {
    await tester.pumpWidget(const VendorApp());

    await tester.tap(find.text('Shows').last);
    await tester.pumpAndSettle();

    expect(find.text('Your shows will appear here.'), findsOneWidget);

    await tester.tap(find.text('Notifications').last);
    await tester.pumpAndSettle();

    expect(find.text('Your notifications will appear here.'), findsOneWidget);
  });
}
