import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_farm_system/main.dart';
import 'package:smart_farm_system/services/farm_data_service.dart';

void main() {
  testWidgets('GrowOS app launches and shows dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => FarmDataService(),
        child: const SmartFarmApp(),
      ),
    );

    // Let animations settle
    await tester.pumpAndSettle();

    // App should render without crashing
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Dashboard shows GrowOS branding', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => FarmDataService(),
        child: const SmartFarmApp(),
      ),
    );

    await tester.pumpAndSettle();

    // GrowOS title should be visible
    expect(find.text('GrowOS'), findsOneWidget);
  });

  testWidgets('Bottom navigation has 4 tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => FarmDataService(),
        child: const SmartFarmApp(),
      ),
    );

    await tester.pumpAndSettle();

    // All 4 nav labels present
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Climate'), findsOneWidget);
    expect(find.text('Plants'), findsOneWidget);
  });
}
