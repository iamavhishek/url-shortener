import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// White sheets on a grey frame. Black acts, red is only ever data. Dark turns
/// the greys around. The same values as `web/src/ui/styles/style.css`.
class Tone extends ThemeExtension<Tone> {
  Tone._({
    required this.dark,
    required this.page,
    required this.surface,
    required this.fill,
    required this.hover,
    required this.line,
    required this.line2,
    required this.text,
    required this.text2,
    required this.hint,
    required this.mute,
    required this.accentPressed,
    required this.onAccent2,
    required this.data,
    required this.positive,
    required this.positiveTint,
    required this.positiveSoft,
    required this.positiveLine,
    required this.negative,
    required this.negativeTint,
    required this.danger,
    required this.dangerPressed,
    required this.code,
    required this.barrier,
    required this.shimmer,
  });

  static final light = Tone._(
    dark: false,
    page: const Color(0xFFECEDF0),
    surface: const Color(0xFFFFFFFF),
    fill: const Color(0xFFF0F1F4),
    hover: const Color(0xFFF8F8FA),
    line: const Color(0xFFE6E7EB),
    line2: const Color(0xFFD6D8DF),
    text: const Color(0xFF15161A),
    text2: const Color(0xFF62666F),
    hint: const Color(0xFF6F737D),
    mute: const Color(0xFFA5A9B3),
    accentPressed: const Color(0xFF34363E),
    onAccent2: const Color(0xFFB9BCC5),
    data: const Color(0xFFE5482D),
    positive: const Color(0xFF1A7A4C),
    positiveTint: const Color(0xFFE3F4EA),
    positiveSoft: const Color(0xFFF1F9F4),
    positiveLine: const Color(0xFFC4E4D1),
    negative: const Color(0xFFB42335),
    negativeTint: const Color(0xFFFBE9EB),
    danger: const Color(0xFFB42335),
    dangerPressed: const Color(0xFF961B2A),
    code: const Color(0xFF15161A),
    barrier: const Color(0x7314161E),
    shimmer: const Color(0xA6FFFFFF),
  );

  static final night = Tone._(
    dark: true,
    page: const Color(0xFF0C0D0F),
    surface: const Color(0xFF17181B),
    fill: const Color(0xFF26282D),
    hover: const Color(0xFF1D1E22),
    line: const Color(0xFF2A2C31),
    line2: const Color(0xFF3B3E46),
    text: const Color(0xFFF1F2F4),
    text2: const Color(0xFFA1A5AF),
    hint: const Color(0xFF858A95),
    mute: const Color(0xFF6A6E79),
    accentPressed: const Color(0xFFD5D7DC),
    onAccent2: const Color(0xFF5A5E68),
    data: const Color(0xFFF0603F),
    positive: const Color(0xFF5ECB91),
    positiveTint: const Color(0xFF17352A),
    positiveSoft: const Color(0xFF15241D),
    positiveLine: const Color(0xFF28503D),
    negative: const Color(0xFFF5828D),
    negativeTint: const Color(0xFF3D1C21),
    danger: const Color(0xFFC62F42),
    dangerPressed: const Color(0xFFAB2436),
    code: const Color(0xFF0C0D0F),
    barrier: const Color(0x99000000),
    shimmer: const Color(0x12FFFFFF),
  );

  final bool dark;
  final Color page;
  final Color surface;
  final Color fill;
  final Color hover;
  final Color line;
  final Color line2;
  final Color text;
  final Color text2;
  final Color hint;
  final Color mute;
  final Color accentPressed;

  /// Quiet text on top of [text], as in the tip of a chart.
  final Color onAccent2;
  final Color data;
  final Color positive;
  final Color positiveTint;
  final Color positiveSoft;
  final Color positiveLine;
  final Color negative;
  final Color negativeTint;

  /// Behind white text, for what can't be undone.
  final Color danger;
  final Color dangerPressed;

  /// Behind code that is meant to be copied. Its text is always light.
  final Color code;
  final Color barrier;
  final Color shimmer;

  late final styles = Styles._(this);

  @override
  Tone copyWith() => this;

  // The two sets switch at once: greys halfway between them are unreadable.
  @override
  Tone lerp(Tone? other, double t) => t < 0.5 ? this : other ?? this;
}

extension Look on BuildContext {
  /// The colours of the theme that is showing.
  Tone get tone => Theme.of(this).extension<Tone>()!;
  Styles get styles => tone.styles;
}

/// Space between the edge of a sheet and what is on it.
const double gutter = 20;
const double controlRadius = 9;
const double controlHeight = 44;

/// Wider than this, the page is a rounded sheet in the middle of the frame.
const double sheetWidth = 720;

extension Columns on TextStyle {
  /// Digits of one width, so numbers line up below each other.
  TextStyle get inColumn =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

class Styles {
  Styles._(this._tone);

  final Tone _tone;

  late final hero = _text(38, 42, FontWeight.w600, tracking: -0.045);
  late final figure = _text(44, 50, FontWeight.w600, tracking: -0.04);
  late final title = _text(25, 31, FontWeight.w600, tracking: -0.03);
  late final stat = _text(20, 28, FontWeight.w600, tracking: -0.03);
  late final sheet = _text(18, 24, FontWeight.w600, tracking: -0.025);
  late final heading = _text(15, 21, FontWeight.w600, tracking: -0.01);
  late final strong = _text(15, 21, FontWeight.w500);
  late final body = _text(15, 22, FontWeight.w400);
  late final bodyMuted = _text(15, 22, FontWeight.w400, color: _tone.text2);
  late final small = _text(13, 19, FontWeight.w400, color: _tone.text2);
  late final label = _text(13, 19, FontWeight.w500);
  late final tiny = _text(12, 17, FontWeight.w400, color: _tone.text2);
  late final button = _text(14, 20, FontWeight.w500);
  late final code = TextStyle(
    fontFamily: 'Menlo',
    fontFamilyFallback: const ['Roboto Mono', 'monospace'],
    fontSize: 13,
    height: 1.5,
    color: _tone.text,
  );

  TextStyle _text(
    double size,
    double height,
    FontWeight weight, {
    Color? color,
    double tracking = 0,
  }) => TextStyle(
    fontFamily: 'Onest',
    fontSize: size,
    height: height / size,
    fontWeight: weight,
    letterSpacing: size * tracking,
    color: color ?? _tone.text,
  );
}

/// The system's own bars, in the colours of the frame.
SystemUiOverlayStyle overlayStyle(Tone tone) => SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: tone.dark ? Brightness.light : Brightness.dark,
  statusBarBrightness: tone.dark ? Brightness.dark : Brightness.light,
  systemNavigationBarColor: tone.page,
  systemNavigationBarIconBrightness: tone.dark
      ? Brightness.light
      : Brightness.dark,
);

final lightTheme = _theme(Tone.light);
final darkTheme = _theme(Tone.night);

ThemeData _theme(Tone tone) => ThemeData(
  extensions: [tone],
  colorScheme: ColorScheme(
    brightness: tone.dark ? Brightness.dark : Brightness.light,
    primary: tone.text,
    onPrimary: tone.surface,
    secondary: tone.text,
    onSecondary: tone.surface,
    surface: tone.surface,
    onSurface: tone.text,
    error: tone.negative,
    onError: tone.surface,
    outline: tone.line2,
  ),
  scaffoldBackgroundColor: tone.surface,
  fontFamily: 'Onest',
  textTheme: TextTheme(
    bodyMedium: tone.styles.body,
    bodyLarge: tone.styles.body,
  ),
  splashFactory: NoSplash.splashFactory,
  highlightColor: tone.fill,
  splashColor: Colors.transparent,
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: tone.text,
    selectionColor: tone.text.withValues(alpha: 0.2),
    selectionHandleColor: tone.text,
  ),
  progressIndicatorTheme: ProgressIndicatorThemeData(color: tone.text),
);
