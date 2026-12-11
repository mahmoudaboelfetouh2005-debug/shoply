import 'package:flutter/foundation.dart';

import '../models/product.dart';

class FavoritesService extends ChangeNotifier {
  final Map<int, Product> _favorites = <int, Product>{};

  List<Product> get items => List<Product>.unmodifiable(_favorites.values);

  int get count => _favorites.length;

  bool get isEmpty => _favorites.isEmpty;

  bool contains(int productId) => _favorites.containsKey(productId);

  bool toggle(Product product) {
    final bool wasFavorite = _favorites.containsKey(product.id);
    if (wasFavorite) {
      _favorites.remove(product.id);
    } else {
      _favorites[product.id] = product;
    }
    notifyListeners();
    return !wasFavorite;
  }

  void remove(int productId) {
    if (_favorites.remove(productId) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_favorites.isEmpty) {
      return;
    }
    _favorites.clear();
    notifyListeners();
  }
}
