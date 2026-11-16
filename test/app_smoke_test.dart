import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_weave/app.dart';
import 'package:nova_weave/core/storage/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('app boots to the Home dashboard with all primary tabs', (
    tester,
  ) async {
    await tester.pumpWidget(NovaWeaveApp(store: LocalStore.inMemory()));
    await tester.pumpAndSettle();

    expect(find.text('NovaWeave'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Crop protection'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Modules'), findsOneWidget);
    expect(find.text('Crop protection'), findsOneWidget);
    expect(find.text('Protect'), findsOneWidget);
    expect(find.text('Market'), findsOneWidget);
  });

  testWidgets('switching to the Protect tab shows the diagnosis UI', (
    tester,
  ) async {
    await tester.pumpWidget(NovaWeaveApp(store: LocalStore.inMemory()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Protect'));
    await tester.pumpAndSettle();

    expect(find.text('AI Crop Protection'), findsOneWidget);
    expect(find.text('Diagnose'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide screens use a navigation rail instead of a bottom bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(NovaWeaveApp(store: LocalStore.inMemory()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
