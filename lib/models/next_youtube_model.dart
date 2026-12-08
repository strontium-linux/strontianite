import 'package:darttubefix/darttubefix.dart';

class NextYoutubeModel {
  NextYoutubeModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.artUri,
    required this.streams,
    required this.length,
    required this.related,
    required this.audioStream,
  });

  final String id;
  final String title;
  final String artist;
  final String artUri;
  final StreamQuery streams;
  final int length;
  final String? related;
  final Stream? audioStream;
}
