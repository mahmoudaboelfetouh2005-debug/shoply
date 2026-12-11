import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoply/app.dart';
import 'package:shoply/utils/app_strings.dart';

void main() {
  void useSmallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> bootApp(WidgetTester tester) async {
    await tester.pumpWidget(const StoreApp());
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('The app boots and reaches the main shell', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    await bootApp(tester);

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text(AppStrings.tabHome), findsWidgets);
  });

  testWidgets('Favorites screen shows the empty state', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    await bootApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text(AppStrings.tabFavorites),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(AppStrings.favoritesEmptyTitle), findsOneWidget);
  });

  testWidgets('Profile form rejects an invalid email', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    await bootApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text(AppStrings.tabProfile),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-email');
    await tester.pump();

    expect(find.text(AppStrings.profileValidationEmail), findsOneWidget);
  });

  testWidgets('Search screen rejects an empty query', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    await bootApp(tester);

    await tester.tap(find.byIcon(Icons.search_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text(AppStrings.searchButton));
    await tester.pump();

    expect(find.text(AppStrings.searchValidationEmpty), findsOneWidget);
  });
}
