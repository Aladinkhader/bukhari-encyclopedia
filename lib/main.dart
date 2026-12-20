import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/home/presentation/pages/main_navigation_page.dart';

void main() {
  runApp(const ProviderScope(child: BukhariApp()));
}

class BukhariApp extends StatelessWidget {
  const BukhariApp({super.key});

  static const Color royalBlue = Color(0xFF073B87);
  static const Color skyBlue = Color(0xFF08BCEB);
  static const Color gold = Color(0xFFD6AD59);
  static const Color pageBackground = Color(0xFFF3F6FA);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'موسوعة البخاري',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: royalBlue,
          primary: royalBlue,
          secondary: skyBlue,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: pageBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: royalBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE8EDF4)),
          ),
        ),
      ),
      home: const MainNavigationPage(),
    );
  }
}
