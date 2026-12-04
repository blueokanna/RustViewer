import 'package:flutter/material.dart';

import 'viewer_motion.dart';
import 'viewer_symbols.dart';

const viewerFontFamily = 'packages/viewer_fonts/Google Sans';
const viewerFontFallback = ['packages/viewer_fonts/HarmonyOS Sans'];

const viewerPanelShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(28)),
);
const viewerDockShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(20)),
);
const viewerSmallShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(8)),
);
const viewerMenuShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
);
const viewerMenuPadding = EdgeInsets.all(4);
const viewerVerticalMenuStyle = MenuStyle(
  shape: WidgetStatePropertyAll(viewerMenuShape),
  padding: WidgetStatePropertyAll(viewerMenuPadding),
);

RoundedRectangleBorder viewerVerticalMenuItemShape(int index, int count) =>
    viewerMenuItemShape(first: index == 0, last: index == count - 1);

RoundedRectangleBorder viewerMenuItemShape({
  required bool first,
  required bool last,
}) {
  const outer = Radius.circular(12);
  const inner = Radius.circular(4);
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: first ? outer : inner,
      bottom: last ? outer : inner,
    ),
  );
}

ButtonStyle viewerVerticalMenuItemStyle(int index, int count) => ButtonStyle(
  shape: WidgetStatePropertyAll(viewerVerticalMenuItemShape(index, count)),
);

final _actionShape = WidgetStateProperty.resolveWith<OutlinedBorder>(
  (states) => states.contains(WidgetState.pressed)
      ? viewerSmallShape
      : const StadiumBorder(),
);

final viewerToggleButtonShape = WidgetStateProperty.resolveWith<OutlinedBorder>(
  (states) {
    if (states.contains(WidgetState.pressed)) return viewerSmallShape;
    if (states.contains(WidgetState.selected)) {
      return const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      );
    }
    return const StadiumBorder();
  },
);

WidgetStateProperty<OutlinedBorder> viewerSplitButtonShape({
  required bool leading,
  bool expanded = false,
}) => WidgetStateProperty.resolveWith((states) {
  final inset = !leading && expanded
      ? 20.0
      : states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered)
      ? 12.0
      : 4.0;
  return RoundedRectangleBorder(
    borderRadius: BorderRadiusDirectional.horizontal(
      start: Radius.circular(leading ? 20 : inset),
      end: Radius.circular(leading ? inset : 20),
    ),
  );
});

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
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLow,
      modalBackgroundColor: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    menuTheme: MenuThemeData(
      submenuIcon: const WidgetStatePropertyAll(
        Icon(Symbols.chevron_right, size: 20),
      ),
      style: viewerVerticalMenuStyle.copyWith(
        backgroundColor: WidgetStatePropertyAll(colors.surfaceContainer),
        elevation: const WidgetStatePropertyAll(3),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surfaceContainer,
      elevation: 3,
      shape: viewerMenuShape,
      menuPadding: viewerMenuPadding,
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
      indicatorShape: const StadiumBorder(),
      height: 64,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceContainerHighest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      // The supported Flutter SDK still defaults to the 2023 indicator.
      // ignore: deprecated_member_use
      year2023: false,
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 500),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 0,
      ).copyWith(shape: _actionShape),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(shape: _actionShape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(shape: _actionShape),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(shape: _actionShape),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(shape: viewerToggleButtonShape),
    ),
    textTheme: base.textTheme.copyWith(
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -.35,
      ),
    ),
  );
}
