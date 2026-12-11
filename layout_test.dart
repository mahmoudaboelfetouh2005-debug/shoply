import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoply/models/product.dart';
import 'package:shoply/routes/app_routes.dart';
import 'package:shoply/screens/product_details_screen.dart';
import 'package:shoply/services/favorites_service.dart';
import 'package:shoply/state/favorites_scope.dart';
import 'package:shoply/theme/app_theme.dart';
import 'package:shoply/widgets/product_card.dart';

void main() {
  final List<Product> fakeProducts = <Product>[
    Product.fromJson(<String, dynamic>{
      'id': 1,
      'title': 'A very long product title used to test text wrapping inside a small card',
      'description': 'A detailed product description used by the details screen test.',
      'category': 'smartphones',
      'brand': 'Apple',
      'price': 1799.99,
      'discountPercentage': 12.5,
      'rating': 4.8,
      'stock': 12,
      'thumbnail': 'https://example.com/thumb.jpg',
      'images': <String>['https://example.com/1.jpg'],
      'tags': <String>['phone'],
    }),
    Product.fromJson(<String, dynamic>{
      'id': 2,
      'title': 'Short',
      'price': 9,
      'rating': 3,
      'stock': 0,
      'thumbnail': 'https://example.com/thumb2.jpg',
    }),
  ];

  void useSmallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('Product card renders without overflow', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);

    await tester.pumpWidget(
      FavoritesScope(
        service: FavoritesService(),
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 262,
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                ProductCard(product: fakeProducts[0]),
                ProductCard(product: fakeProducts[1]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(ProductCard), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tapping the card opens details with the same product data', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);

    await tester.pumpWidget(
      FavoritesScope(
        service: FavoritesService(),
        child: MaterialApp(
          theme: AppTheme.light,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: Scaffold(
            body: GridView.count(
              crossAxisCount: 2,
              mainAxisExtent: 262,
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                ProductCard(product: fakeProducts[0]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(ProductCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    expect(
      find.text(fakeProducts[0].title),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });
}
