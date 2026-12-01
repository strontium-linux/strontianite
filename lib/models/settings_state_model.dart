class SettingsStateModel {
  const SettingsStateModel({
    required this.displayBatteryIndicator,
    required this.isHorizontal,
    required this.wakelockOnClock,
    required this.youtubeCookie,
  });

  final bool displayBatteryIndicator;
  final bool isHorizontal;
  final bool wakelockOnClock;
  final String youtubeCookie;

  Map<String, dynamic> toJson() {
    return {
      'displayBatteryIndicator': displayBatteryIndicator,
      'isHorizontal': isHorizontal,
      'youtubeCookie': youtubeCookie,
    };
  }

  factory SettingsStateModel.fromJson(Map<String, dynamic> json) {
    return SettingsStateModel(
      displayBatteryIndicator: json['displayBatteryIndicator'] ?? true,
      isHorizontal: json['isHorizontal'] ?? false,
      wakelockOnClock: json['wakelockOnClock'] ?? false,
      youtubeCookie: json['youtubeCookie'] ?? '',
    );
  }

  SettingsStateModel copyWith({
    bool? displayBatteryIndicator,
    bool? isHorizontal,
    bool? wakelockOnClock,
    String? youtubeCookie,
  }) {
    return SettingsStateModel(
      displayBatteryIndicator:
          displayBatteryIndicator ?? this.displayBatteryIndicator,
      isHorizontal: isHorizontal ?? this.isHorizontal,
      wakelockOnClock: wakelockOnClock ?? this.wakelockOnClock,
      youtubeCookie: youtubeCookie ?? this.youtubeCookie,
    );
  }
}
