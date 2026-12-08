enum PadAnchor { bottom, top, left, right, free }

enum CursorStyle { arrow, dot, cross }

/// Immutable presentation of every touchpad preference.
final class TouchpadSettings {
  const TouchpadSettings({
    this.opacity = 0.94,
    this.scale = 1,
    this.sensitivity = 1.8,
    this.cursorScale = 1,
    this.cursorColor = 0xFFE25B45,
    this.cursorStyle = CursorStyle.arrow,
    this.longPressMs = 500,
    this.swipeDistanceDp = 200,
    this.haptic = true,
    this.anchor = PadAnchor.bottom,
    this.freeX = 0,
    this.freeY = 0,
    this.startOnBoot = true,
    this.onboarded = false,
  });

  final double opacity;
  final double scale;
  final double sensitivity;
  final double cursorScale;
  final int cursorColor;
  final CursorStyle cursorStyle;
  final int longPressMs;
  final double swipeDistanceDp;
  final bool haptic;
  final PadAnchor anchor;
  final int freeX;
  final int freeY;
  final bool startOnBoot;
  final bool onboarded;

  static const _anchors = {
    'bottom': PadAnchor.bottom,
    'top': PadAnchor.top,
    'left': PadAnchor.left,
    'right': PadAnchor.right,
    'free': PadAnchor.free,
  };

  TouchpadSettings clamped() {
    return TouchpadSettings(
      opacity: opacity.clamp(0.45, 1).toDouble(),
      scale: scale.clamp(0.75, 1.45).toDouble(),
      sensitivity: sensitivity.clamp(0.6, 4).toDouble(),
      cursorScale: cursorScale.clamp(0.7, 2.2).toDouble(),
      cursorColor: cursorColor,
      cursorStyle: cursorStyle,
      longPressMs: longPressMs.clamp(250, 1500).toInt(),
      swipeDistanceDp: swipeDistanceDp.clamp(80, 480).toDouble(),
      haptic: haptic,
      anchor: anchor,
      freeX: freeX,
      freeY: freeY,
      startOnBoot: startOnBoot,
      onboarded: onboarded,
    );
  }

  TouchpadSettings copyWith({
    double? opacity,
    double? scale,
    double? sensitivity,
    double? cursorScale,
    int? cursorColor,
    CursorStyle? cursorStyle,
    int? longPressMs,
    double? swipeDistanceDp,
    bool? haptic,
    PadAnchor? anchor,
    int? freeX,
    int? freeY,
    bool? startOnBoot,
    bool? onboarded,
  }) {
    return TouchpadSettings(
      opacity: opacity ?? this.opacity,
      scale: scale ?? this.scale,
      sensitivity: sensitivity ?? this.sensitivity,
      cursorScale: cursorScale ?? this.cursorScale,
      cursorColor: cursorColor ?? this.cursorColor,
      cursorStyle: cursorStyle ?? this.cursorStyle,
      longPressMs: longPressMs ?? this.longPressMs,
      swipeDistanceDp: swipeDistanceDp ?? this.swipeDistanceDp,
      haptic: haptic ?? this.haptic,
      anchor: anchor ?? this.anchor,
      freeX: freeX ?? this.freeX,
      freeY: freeY ?? this.freeY,
      startOnBoot: startOnBoot ?? this.startOnBoot,
      onboarded: onboarded ?? this.onboarded,
    );
  }

  Map<String, Object> toJson() {
    return {
      'opacity': opacity,
      'scale': scale,
      'sensitivity': sensitivity,
      'cursorScale': cursorScale,
      'cursorColor': cursorColor,
      'cursorStyle': cursorStyle.name,
      'longPressMs': longPressMs,
      'swipeDistanceDp': swipeDistanceDp,
      'haptic': haptic,
      'anchor': anchor.name,
      'freeX': freeX,
      'freeY': freeY,
      'startOnBoot': startOnBoot,
      'onboarded': onboarded,
    };
  }

  factory TouchpadSettings.fromJson(Map<String, Object?> json) {
    return TouchpadSettings(
      opacity: _asDouble(json['opacity'], 0.94),
      scale: _asDouble(json['scale'], 1),
      sensitivity: _asDouble(json['sensitivity'], 1.8),
      cursorScale: _asDouble(json['cursorScale'], 1),
      cursorColor: _asInt(json['cursorColor'], 0xFFE25B45),
      cursorStyle: CursorStyle.values.asNameMap()['${json['cursorStyle']}'] ?? CursorStyle.arrow,
      longPressMs: _asInt(json['longPressMs'], 500),
      swipeDistanceDp: _asDouble(json['swipeDistanceDp'], 200),
      haptic: json['haptic'] is bool ? json['haptic']! as bool : true,
      anchor: _anchors['${json['anchor']}'] ?? PadAnchor.bottom,
      freeX: _asInt(json['freeX'], 0),
      freeY: _asInt(json['freeY'], 0),
      startOnBoot: json['startOnBoot'] is bool ? json['startOnBoot']! as bool : true,
      onboarded: json['onboarded'] == true,
    ).clamped();
  }

  static double _asDouble(Object? value, double fallback) {
    if (value is num) return value.toDouble();
    return fallback;
  }

  static int _asInt(Object? value, int fallback) {
    if (value is num) return value.toInt();
    return fallback;
  }

  @override
  bool operator ==(Object other) {
    return other is TouchpadSettings &&
        other.opacity == opacity &&
        other.scale == scale &&
        other.sensitivity == sensitivity &&
        other.cursorScale == cursorScale &&
        other.cursorColor == cursorColor &&
        other.cursorStyle == cursorStyle &&
        other.longPressMs == longPressMs &&
        other.swipeDistanceDp == swipeDistanceDp &&
        other.haptic == haptic &&
        other.anchor == anchor &&
        other.freeX == freeX &&
        other.freeY == freeY &&
        other.startOnBoot == startOnBoot &&
        other.onboarded == onboarded;
  }

  @override
  int get hashCode => Object.hash(
    opacity,
    scale,
    sensitivity,
    cursorScale,
    cursorColor,
    cursorStyle,
    longPressMs,
    swipeDistanceDp,
    haptic,
    anchor,
    freeX,
    freeY,
    startOnBoot,
    onboarded,
  );
}
