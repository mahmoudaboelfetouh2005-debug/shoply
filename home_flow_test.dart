import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shoply/models/product.dart';
import 'package:shoply/routes/app_routes.dart';
import 'package:shoply/screens/home_screen.dart';
import 'package:shoply/screens/product_details_screen.dart';
import 'package:shoply/services/api_service.dart';
import 'package:shoply/services/favorites_service.dart';
import 'package:shoply/state/favorites_scope.dart';
import 'package:shoply/theme/app_theme.dart';
import 'package:shoply/widgets/product_card.dart';

void main() {
  const String productsJson = '''
  {
    "products": [
      {"id": 1, "title": "iPhone 9", "description": "Test phone", "category": "smartphones",
       "brand": "Apple", "price": 549.0, "discountPercentage": 12.96, "rating": 4.69,
       "stock": 94, "thumbnail": "https://example.com/1.jpg",
       "images": ["https://example.com/1.jpg"], "tags": ["phone"]},
      {"id": 2, "title": "MacBook Pro with a very long product name to test wrapping", "description": "Laptop",
       "category": "laptops", "brand": "Apple", "price": 1749.99, "discountPercentage": 0,
       "rating": 4.2, "stock": 0, "thumbnail": "https://example.com/2.jpg",
       "images": [], "tags": []},
      {"id": 3, "title": "Samsung Universe 9", "description": "Phone", "category": "smartphones",
       "brand": "Samsung", "price": 1249.0, "discountPercentage": 5, "rating": 4.1,
       "stock": 10, "thumbnail": "https://example.com/3.jpg",
       "images": ["https://example.com/3.jpg"], "tags": []},
      {"id": 4, "title": "Smart Watch", "description": "Watch", "category": "smartwatches",
       "brand": "X", "price": 99.99, "discountPercentage": 3, "rating": 3.9,
       "stock": 5, "thumbnail": "https://example.com/4.jpg",
       "images": [], "tags": []}
    ],
    "total": 4, "skip": 0, "limit": 30
  }
  ''';

  void useSmallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Widget wrap(Widget child) {
    return FavoritesScope(
      service: FavoritesService(),
      child: MaterialApp(
        theme: AppTheme.light,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: Scaffold(body: child),
      ),
    );
  }

  ApiService buildApiService() {
    final MockClient client = MockClient((http.Request request) async {
      return http.Response(
        productsJson,
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });
    return ApiService(client: client);
  }

  testWidgets('Home screen renders the product grid and filters by category', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);

    await tester.pumpWidget(wrap(HomeScreen(apiService: buildApiService())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(ProductCard), findsWidgets);
    expect(find.text('iPhone 9'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('laptops').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('iPhone 9'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tapping a product opens the details screen with its data', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);

    await tester.pumpWidget(wrap(HomeScreen(apiService: buildApiService())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('iPhone 9'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    expect(find.text('Test phone'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Adding a favorite updates the counter', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);

    await tester.pumpWidget(wrap(HomeScreen(apiService: buildApiService())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final Finder heart = find.byIcon(Icons.favorite_border_rounded).first;
    await tester.tap(heart);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Product.fromJson parses JSON correctly', (
    WidgetTester tester,
  ) async {
    final Product product = Product.fromJson(
      jsonDecode(
        '{"id": 5, "title": "Test", "price": 100, "discountPercentage": 25,'
        ' "rating": 4.5, "stock": 3, "thumbnail": "u", "images": ["a","b"]}',
      ) as Map<String, dynamic>,
    );

    expect(product.id, 5);
    expect(product.hasDiscount, isTrue);
    expect(product.finalPrice, closeTo(75, 0.001));
    expect(product.gallery.length, 2);
    expect(product.isAvailable, isTrue);
  });
}
