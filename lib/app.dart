import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/musik_service.dart';

class QalamkuApp extends StatelessWidget {
  const QalamkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qalamku',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      navigatorObservers: [routeObserver],
      home: const SplashScreen(),
    );
  }
}