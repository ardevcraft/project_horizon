import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/theme/presentation/screens/studio_screen.dart';

class HorizonThemeStudioApp extends StatelessWidget {
  const HorizonThemeStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Horizon Theme Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const StudioScreen(),
    );
  }
}
