/// Material 3 theme and WCAG AA (>= 4.5:1) statement chip color extension.
library;

import 'package:material_ui/material_ui.dart';

/// Semantic colors for liked (`+`) and disliked (`-`) statement chips.
@immutable
class ChipSentimentColors extends ThemeExtension<ChipSentimentColors> {
  const ChipSentimentColors({
    required this.likedBackground,
    required this.likedForeground,
    required this.likedBorder,
    required this.dislikedBackground,
    required this.dislikedForeground,
    required this.dislikedBorder,
    required this.maybeBackground,
    required this.maybeForeground,
  });

  /// High-contrast light palette (contrast ratios > 7:1).
  static const ChipSentimentColors light = ChipSentimentColors(
    likedBackground: Color(0xFFE6F4EA),
    likedForeground: Color(0xFF0D5229),
    likedBorder: Color(0xFF1E7E3E),
    dislikedBackground: Color(0xFFFCE8E6),
    dislikedForeground: Color(0xFF8C1D18),
    dislikedBorder: Color(0xFFC5221F),
    maybeBackground: Color(0xFFFEF7E0),
    maybeForeground: Color(0xFF7A4B00),
  );

  /// High-contrast dark palette (contrast ratios > 7:1).
  static const ChipSentimentColors dark = ChipSentimentColors(
    likedBackground: Color(0xFF123821),
    likedForeground: Color(0xFFB7F0C8),
    likedBorder: Color(0xFF4CAF6E),
    dislikedBackground: Color(0xFF471816),
    dislikedForeground: Color(0xFFFFC9C4),
    dislikedBorder: Color(0xFFEF6B63),
    maybeBackground: Color(0xFF42310C),
    maybeForeground: Color(0xFFFFE09A),
  );

  final Color likedBackground;
  final Color likedForeground;
  final Color likedBorder;
  final Color dislikedBackground;
  final Color dislikedForeground;
  final Color dislikedBorder;
  final Color maybeBackground;
  final Color maybeForeground;

  /// Looks up [ChipSentimentColors] from [context], defaulting to [light].
  static ChipSentimentColors of(BuildContext context) {
    final ext = Theme.of(context).extension<ChipSentimentColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  ChipSentimentColors copyWith({
    Color? likedBackground,
    Color? likedForeground,
    Color? likedBorder,
    Color? dislikedBackground,
    Color? dislikedForeground,
    Color? dislikedBorder,
    Color? maybeBackground,
    Color? maybeForeground,
  }) {
    return ChipSentimentColors(
      likedBackground: likedBackground ?? this.likedBackground,
      likedForeground: likedForeground ?? this.likedForeground,
      likedBorder: likedBorder ?? this.likedBorder,
      dislikedBackground: dislikedBackground ?? this.dislikedBackground,
      dislikedForeground: dislikedForeground ?? this.dislikedForeground,
      dislikedBorder: dislikedBorder ?? this.dislikedBorder,
      maybeBackground: maybeBackground ?? this.maybeBackground,
      maybeForeground: maybeForeground ?? this.maybeForeground,
    );
  }

  @override
  ChipSentimentColors lerp(
    ThemeExtension<ChipSentimentColors>? other,
    double t,
  ) {
    if (other is! ChipSentimentColors) return this;
    return ChipSentimentColors(
      likedBackground: Color.lerp(likedBackground, other.likedBackground, t)!,
      likedForeground: Color.lerp(likedForeground, other.likedForeground, t)!,
      likedBorder: Color.lerp(likedBorder, other.likedBorder, t)!,
      dislikedBackground: Color.lerp(
        dislikedBackground,
        other.dislikedBackground,
        t,
      )!,
      dislikedForeground: Color.lerp(
        dislikedForeground,
        other.dislikedForeground,
        t,
      )!,
      dislikedBorder: Color.lerp(dislikedBorder, other.dislikedBorder, t)!,
      maybeBackground: Color.lerp(maybeBackground, other.maybeBackground, t)!,
      maybeForeground: Color.lerp(maybeForeground, other.maybeForeground, t)!,
    );
  }
}

/// Builds the Material 3 light or dark [ThemeData] for Physics Job Explorer.
ThemeData buildJobFinderTheme({Brightness brightness = Brightness.light}) {
  const seed = Color(0xFF3730A3); // Indigo-slate
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    extensions: <ThemeExtension<dynamic>>[
      brightness == Brightness.dark
          ? ChipSentimentColors.dark
          : ChipSentimentColors.light,
    ],
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
    ),
  );
}
