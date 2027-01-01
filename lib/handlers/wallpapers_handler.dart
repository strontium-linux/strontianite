import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:strontianite/main.dart';
import 'package:strontianite/providers/wallpapers_provider.dart';

class WallpapersHandler {
  static List<String> _wallpapers = [];

  static Future<void> init() async {
    final manifestContent = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifestContent.listAssets();

    final List<String> wallpaperPaths = assets
        .where((key) => key.contains('assets/images/wallpapers'))
        .toList();

    _wallpapers = wallpaperPaths;
  }

  static List<String> getWallpapers() {
    return _wallpapers;
  }

  static Future<List<File>> getCustomWallpapers() async {
    final supportDirectory = await getApplicationSupportDirectory();
    final customWallpapersFolder = Directory(
      p.join(supportDirectory.path, 'custom_wallpapers'),
    );

    return await customWallpapersFolder.exists()
        ? await customWallpapersFolder
              .list()
              .where((entity) => entity is File)
              .cast<File>()
              .toList()
        : <File>[];
  }

  static Future<Map<String, dynamic>> getOnlineWallpapers() async {
    final uri = Uri.parse(
      'https://wallpaper-service.ingstudios.dev/wallpapers/get-wallpapers-metadata',
    );
    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );
    return jsonDecode(response.body);
  }

  static String buildOnlineWallpaperUrl(String path) {
    final url =
        'https://wallpaper-service.ingstudios.dev/wallpapers/get-wallpaper?path=$path';
    debugPrint('URL: $url');
    return url;
  }

  static Future<void> addCustomWallpaper(File file) async {
    final supportDirectory = await getApplicationSupportDirectory();
    final customWallpapersFolder = Directory(
      p.join(supportDirectory.path, 'custom_wallpapers'),
    );

    debugPrint(
      "Copying custom wallpaper from ${file.path} to custom wallpaper folder.",
    );

    try {
      await customWallpapersFolder.create(recursive: true);
      await file.copy(
        '${customWallpapersFolder.path}/${p.basename(file.path)}',
      );
      debugPrint("Successfully copied custom wallpaper.");
    } on FileSystemException catch (e) {
      debugPrint(
        "Failed to copy custom wallpaper to custom wallpaper folder: $e",
      );
    }
  }

  static Future<void> deleteCustomWallpaper(File file) async {
    try {
      await file.delete();
      await container
          .read(wallpapersProvider.notifier)
          .updateWallpaper('', false, false);
    } on PathNotFoundException {
      debugPrint("Custom wallpaper at ${file.path} was already deleted.");
    } on FileSystemException catch (e) {
      debugPrint("Deletion of custom wallpaper failed: $e");
    }
  }
}
