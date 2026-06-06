import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:alconnect/core/constants/app_constants.dart';

import 'bindings/app_bindings.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';

/// Root application widget with theme, bindings, and named route setup.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialBinding: AppBindings(),
      initialRoute: AppRouter.initialRoute,
      getPages: AppRouter.pages,
    );
  }
}
