
import 'package:flutter/material.dart';

import '../../features/home/presentation/pages/main_navigation_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
  ) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const MainNavigationPage(),
        );

      case AppRoutes.search:
        return MaterialPageRoute(
          builder: (_) => const SearchPage(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const MainNavigationPage(),
        );
    }
  }
}
