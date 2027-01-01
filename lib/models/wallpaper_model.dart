class WallpaperModel {
  WallpaperModel({required this.url, required this.online, required this.custom});

  final String url;
  final bool online;
  final bool custom;

  factory WallpaperModel.fromJson(Map<String, dynamic> json) {
    return WallpaperModel(
      url: json['url'] ?? '',
      online: json['online'] ?? false,
      custom: json['custom'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'url': url, 'online': online, 'custom': custom};
  }
}
