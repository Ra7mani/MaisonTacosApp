// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:maisontacos/main.dart';
import 'package:maisontacos/providers/order_provider.dart';
import 'package:maisontacos/repositories/app_database.dart';

void main() {
  testWidgets('app builds', (WidgetTester tester) async {
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => OrderProvider(AppDatabase.instance),
      child: const MaisonTacosApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Maison Tacos Gabes'), findsOneWidget);
  });
}
