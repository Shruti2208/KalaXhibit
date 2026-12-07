import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_router.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: KalaXhibitApp()));
}

class KalaXhibitApp extends StatefulWidget {
  const KalaXhibitApp({super.key});

  @override
  State<KalaXhibitApp> createState() => _KalaXhibitAppState();
}

class _KalaXhibitAppState extends State<KalaXhibitApp> {
  late final _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppTheme.appName,
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
