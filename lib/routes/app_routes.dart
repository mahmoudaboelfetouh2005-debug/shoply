import 'package:flutter/material.dart';

import '../models/product.dart';
import '../screens/main_shell.dart';
import '../screens/product_details_screen.dart';
import '../screens/search_screen.dart';
import '../screens/splash_screen.dart';
import '../theme/app_colors.dart';
import '../utils/app_strings.dart';
import '../widgets/store_app_bar.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/';
  static const String main = '/main';
  static const String productDetails = '/product-details';
  static const String search = '/search';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute<dynamic>(
          builder: (BuildContext context) => const SplashScreen(),
          settings: settings,
        );
      case main:
        return MaterialPageRoute<dynamic>(
          builder: (BuildContext context) => const MainShell(),
          settings: settings,
        );
      case search:
        return MaterialPageRoute<dynamic>(
          builder: (BuildContext context) => const SearchScreen(),
          settings: settings,
        );
      case productDetails:
        final Object? arguments = settings.arguments;
        if (arguments is Product) {
          return MaterialPageRoute<dynamic>(
            builder: (BuildContext context) =>
                ProductDetailsScreen(product: arguments),
            settings: settings,
          );
        }
        return MaterialPageRoute<dynamic>(
          builder: (BuildContext context) => const _UnknownRouteScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute<dynamic>(
          builder: (BuildContext context) => const _UnknownRouteScreen(),
          settings: settings,
        );
    }
  }
}

class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const StoreAppBar(title: AppStrings.unknownRouteTitle),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.link_off_rounded,
                size: 56,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 14),
              Text(
                AppStrings.unknownRouteMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.main,
                    (Route<dynamic> route) => false,
                  );
                },
                child: const Text(AppStrings.backToHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
