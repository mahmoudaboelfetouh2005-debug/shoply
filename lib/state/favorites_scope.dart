import 'package:flutter/widgets.dart';

import '../services/favorites_service.dart';

class FavoritesScope extends InheritedNotifier<FavoritesService> {
  const FavoritesScope({
    super.key,
    required FavoritesService service,
    required super.child,
  }) : super(notifier: service);

  static FavoritesService of(BuildContext context) {
    final FavoritesScope? scope =
        context.dependOnInheritedWidgetOfExactType<FavoritesScope>();
    assert(
      scope != null,
      'FavoritesScope.of() was called without a FavoritesScope ancestor.',
    );
    return scope!.notifier!;
  }
}
