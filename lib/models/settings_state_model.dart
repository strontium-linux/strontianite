class SettingsStateModel {
  const SettingsStateModel({
    required this.displayBatteryIndicator,
    required this.isHorizontal,
    required this.wakelockOnClock,
    required this.youtubeCookie,
    required this.homeAssistantAddress,
    required this.homeAssistantToken,
    required this.uiScale,
    required this.themeColor,
  });

  final bool displayBatteryIndicator;
  final bool isHorizontal;
  final bool wakelockOnClock;
  final String youtubeCookie;
  final String homeAssistantAddress;
  final String homeAssistantToken;
  final int uiScale;
  final String themeColor;

  Map<String, dynamic> toJson() {
    return {
      'displayBatteryIndicator': displayBatteryIndicator,
      'isHorizontal': isHorizontal,
      'youtubeCookie': youtubeCookie,
      'homeAssistantAddress': homeAssistantAddress,
      'homeAssistantToken': homeAssistantToken,
      'uiScale': uiScale,
      'themeColor': themeColor,
    };
  }

  factory SettingsStateModel.fromJson(Map<String, dynamic> json) {
    return SettingsStateModel(
      displayBatteryIndicator: json['displayBatteryIndicator'] ?? true,
      isHorizontal: json['isHorizontal'] ?? false,
      wakelockOnClock: json['wakelockOnClock'] ?? false,
      youtubeCookie: json['youtubeCookie'] ?? '',
      homeAssistantAddress: json['homeAssistantAddress'] ?? '',
      homeAssistantToken: json['homeAssistantToken'] ?? '',
      uiScale: json['uiScale'] ?? 600,
      themeColor: json['themeColor'] ?? '#FF00BC',
    );
  }

  SettingsStateModel copyWith({
    bool? displayBatteryIndicator,
    bool? isHorizontal,
    bool? wakelockOnClock,
    String? youtubeCookie,
    String? homeAssistantAddress,
    String? homeAssistantToken,
    int? uiScale,
    String? themeColor,
  }) {
    return SettingsStateModel(
      displayBatteryIndicator:
          displayBatteryIndicator ?? this.displayBatteryIndicator,
      isHorizontal: isHorizontal ?? this.isHorizontal,
      wakelockOnClock: wakelockOnClock ?? this.wakelockOnClock,
      youtubeCookie: youtubeCookie ?? this.youtubeCookie,
      homeAssistantAddress: homeAssistantAddress ?? this.homeAssistantAddress,
      homeAssistantToken: homeAssistantToken ?? this.homeAssistantToken,
      uiScale: uiScale ?? this.uiScale,
      themeColor: themeColor ?? this.themeColor,
    );
  }
}
