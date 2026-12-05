import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const appName = 'KalaXhibit';
  static const logoAsset = 'assets/logo.png';
  static const tagline = 'A world of art, without walls.';
  static const logoLabel = '$appName. $tagline';
  static const logoWidth = 300.0;
  static const minimumGutter = 24.0;
  static const maximumContentWidth = 1680.0;

  static const mutedText = Color(0xFF625B51);
  static const frameBackground = Color(0xFFF1ECE3);
  static const ink = Color(0xFF172934);
  static const onInk = Color(0xFFE6EBEF);
  static const onInkStrong = Color(0xFFFFFFFF);

  static const collectionHeading = TextStyle(
    color: heroSoftIvory,
    fontFamily: 'Lora',
    fontSize: 32,
    fontWeight: FontWeight.w600,
  );
  static const mutedLabel = TextStyle(color: mutedText);
  static const artworkLabelTitle = TextStyle(
    color: onInkStrong,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  static const artworkLabelCredit = TextStyle(color: onInk, fontSize: 13);
  static const heroIvory = Color(0xFFF8F3E9);
  static const heroIndigo = Color(0xFF191B2C);
  static const heroPanel = Color(0xFF222538);
  static const heroPanelBorder = Color(0xFF46495C);
  static const heroTerracotta = Color(0xFFA44B2C);
  static const deepClay = Color(0xFF743B2C);
  static const heroGold = Color(0xFFCBA35D);
  static const heroInk = Color(0xFF292722);
  static const heroSoftIvory = Color(0xFFF3EEE5);
  static const heroSand = Color(0xFFD8CFC0);

  static const heroTitle = TextStyle(
    color: heroSoftIvory,
    fontFamily: 'Lora',
    fontWeight: FontWeight.w700,
    height: 1.15,
  );
  static const heroBody = TextStyle(color: heroSand, fontSize: 16);
  static const heroControl = TextStyle(fontSize: 17);
  static const spotlightHeading = TextStyle(
    color: heroSoftIvory,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
  );
  static const spotlightLabel = TextStyle(
    color: heroSoftIvory,
    fontSize: 15,
    letterSpacing: 0.8,
  );
  static const spotlightTitle = TextStyle(
    color: heroSoftIvory,
    fontSize: 22,
    fontWeight: FontWeight.w600,
  );
  static const spotlightBody = TextStyle(color: heroSoftIvory);
  static const spotlightControlSide = BorderSide(color: heroSoftIvory);

  static final frameShadow = BoxShadow(
    color: ink.withAlpha(41),
    blurRadius: 12,
    offset: const Offset(0, 5),
  );

  static final ThemeData dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: heroTerracotta,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: heroIndigo,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
