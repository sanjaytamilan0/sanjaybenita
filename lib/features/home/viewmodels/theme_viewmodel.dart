import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/wedding_theme_palette.dart';

class WeddingThemeState {
  final WeddingThemeType themeType;
  final WeddingThemeColors colors;

  const WeddingThemeState({
    required this.themeType,
    required this.colors,
  });

  WeddingThemeState copyWith({
    WeddingThemeType? themeType,
    WeddingThemeColors? colors,
  }) {
    return WeddingThemeState(
      themeType: themeType ?? this.themeType,
      colors: colors ?? this.colors,
    );
  }
}

final weddingThemeStateProvider =
    StateNotifierProvider<WeddingThemeNotifier, WeddingThemeState>((ref) {
  return WeddingThemeNotifier();
});

class WeddingThemeNotifier extends StateNotifier<WeddingThemeState> {
  WeddingThemeNotifier()
      : super(WeddingThemeState(
          themeType: WeddingThemeType.royalMaroonGold,
          colors: WeddingThemeColors.fromType(WeddingThemeType.royalMaroonGold),
        )) {
    AppColors.applyTheme(state.colors, state.themeType);
  }

  void setTheme(WeddingThemeType theme) {
    final newColors = WeddingThemeColors.fromType(theme);
    state = state.copyWith(themeType: theme, colors: newColors);
    AppColors.applyTheme(newColors, theme);
  }
}
