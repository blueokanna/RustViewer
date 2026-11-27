import 'package:flutter/material.dart';

import 'viewer_motion.dart';
import 'viewer_symbols.dart';

const viewerFontFamily = 'packages/viewer_fonts/Google Sans';
const viewerFontFallback = ['packages/viewer_fonts/HarmonyOS Sans'];

const viewerPanelShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(28)),
);

ThemeData viewerTheme(
  Brightness brightness, {
  required Iterable<ThemeExtension<dynamic>> extensions,
  required ScrollbarThemeData scrollbarTheme,
}) {
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xff006b66),
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.expressive,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    fontFamily: viewerFontFamily,
    fontFamilyFallback: viewerFontFallback,
  );
  return base.copyWith(
    extensions: extensions,
    pageTransitionsTheme: ViewerMotion.pages,
    scaffoldBackgroundColor: colors.surface,
    cardColor: colors.surfaceContainer,
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      shape: viewerPanelShape,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerHigh,
      shape: viewerPanelShape,
    ),
    menuTheme: MenuThemeData(
      submenuIcon: const WidgetStatePropertyAll(
        Icon(Symbols.chevron_right, size: 20),
      ),
      style: MenuStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(Symbols.arrow_back),
      closeButtonIconBuilder: (_) => const Icon(Symbols.close),
      drawerButtonIconBuilder: (_) => const Icon(Symbols.menu),
      endDrawerButtonIconBuilder: (_) => const Icon(Symbols.menu_open),
    ),
    scrollbarTheme: scrollbarTheme,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainer,
      indicatorColor: colors.secondaryContainer,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceContainerHighest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 500),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
    ),
    textTheme: base.textTheme.copyWith(
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -.35,
      ),
    ),
  );
}
