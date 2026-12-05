import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/gallery/presentation/gallery_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: KalaXhibitApp()));
}

class KalaXhibitApp extends StatelessWidget {
  const KalaXhibitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppTheme.appName,
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      home: const Scaffold(body: SafeArea(child: GalleryScreen())),
    );
  }
}
