import 'package:flutter/foundation.dart';

@immutable
class LarksKeyboardLayout {
  const LarksKeyboardLayout({
    required this.layout,
    this.variant = '',
    this.displayName = '',
  });

  final String layout;
  final String variant;
  final String displayName;

  factory LarksKeyboardLayout.fromJson(Map<String, Object?> json) {
    return LarksKeyboardLayout(
      layout: json['layout'] as String? ?? '',
      variant: json['variant'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
    );
  }

  Map<String, Object> toApplyJson() => <String, Object>{
    'layout': layout,
    'variant': variant,
  };

  String get label => displayName.isNotEmpty
      ? displayName
      : variant.isEmpty
      ? layout
      : '$layout ($variant)';

  LarksKeyboardLayout copyWith({
    String? layout,
    String? variant,
    String? displayName,
  }) {
    return LarksKeyboardLayout(
      layout: layout ?? this.layout,
      variant: variant ?? this.variant,
      displayName: displayName ?? this.displayName,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LarksKeyboardLayout &&
        other.layout == layout &&
        other.variant == variant &&
        other.displayName == displayName;
  }

  @override
  int get hashCode => Object.hash(layout, variant, displayName);
}

@immutable
class LarksKeyboardConfiguration {
  const LarksKeyboardConfiguration({
    required this.revision,
    required this.layouts,
    required this.options,
    required this.repeatDelayMs,
    required this.repeatRateHz,
    required this.activeLayout,
  });

  const LarksKeyboardConfiguration.defaults()
    : revision = 0,
      layouts = const <LarksKeyboardLayout>[
        LarksKeyboardLayout(layout: 'us', displayName: 'English (US)'),
      ],
      options = const <String>[],
      repeatDelayMs = 600,
      repeatRateHz = 25,
      activeLayout = 0;

  final int revision;
  final List<LarksKeyboardLayout> layouts;
  final List<String> options;
  final int repeatDelayMs;
  final int repeatRateHz;
  final int activeLayout;

  factory LarksKeyboardConfiguration.fromJson(Map<String, Object?> json) {
    final layouts = (json['layouts'] as List<Object?>? ?? const <Object?>[])
        .whereType<Map<String, Object?>>()
        .map(LarksKeyboardLayout.fromJson)
        .toList(growable: false);
    final activeLayout = json['active_layout'] as int? ?? 0;
    if (layouts.isEmpty || activeLayout < 0 || activeLayout >= layouts.length) {
      throw const FormatException('invalid keyboard layout configuration');
    }
    return LarksKeyboardConfiguration(
      revision: json['revision'] as int? ?? 0,
      layouts: List<LarksKeyboardLayout>.unmodifiable(layouts),
      options: List<String>.unmodifiable(
        (json['options'] as List<Object?>? ?? const <Object?>[])
            .whereType<String>(),
      ),
      repeatDelayMs: json['repeat_delay_ms'] as int? ?? 600,
      repeatRateHz: json['repeat_rate_hz'] as int? ?? 25,
      activeLayout: activeLayout,
    );
  }

  Map<String, Object> toApplyJson() => <String, Object>{
    'layouts': <Map<String, Object>>[
      for (final layout in layouts) layout.toApplyJson(),
    ],
    'options': options,
    'repeatDelayMs': repeatDelayMs,
    'repeatRateHz': repeatRateHz,
  };

  LarksKeyboardLayout get active => layouts[activeLayout];

  LarksKeyboardConfiguration copyWith({
    int? revision,
    List<LarksKeyboardLayout>? layouts,
    List<String>? options,
    int? repeatDelayMs,
    int? repeatRateHz,
    int? activeLayout,
  }) {
    return LarksKeyboardConfiguration(
      revision: revision ?? this.revision,
      layouts: List<LarksKeyboardLayout>.unmodifiable(layouts ?? this.layouts),
      options: List<String>.unmodifiable(options ?? this.options),
      repeatDelayMs: repeatDelayMs ?? this.repeatDelayMs,
      repeatRateHz: repeatRateHz ?? this.repeatRateHz,
      activeLayout: activeLayout ?? this.activeLayout,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LarksKeyboardConfiguration &&
        other.revision == revision &&
        listEquals(other.layouts, layouts) &&
        listEquals(other.options, options) &&
        other.repeatDelayMs == repeatDelayMs &&
        other.repeatRateHz == repeatRateHz &&
        other.activeLayout == activeLayout;
  }

  @override
  int get hashCode => Object.hash(
    revision,
    Object.hashAll(layouts),
    Object.hashAll(options),
    repeatDelayMs,
    repeatRateHz,
    activeLayout,
  );
}
