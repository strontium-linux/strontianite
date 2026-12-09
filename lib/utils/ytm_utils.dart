import 'dart:convert';

import 'package:darttubefix/darttubefix.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:strontianite/main.dart';
import 'package:strontianite/models/lyrics_model.dart';
import 'package:strontianite/models/next_youtube_model.dart';
import 'package:strontianite/models/play_model.dart';
import 'package:strontianite/models/synced_lyrics_model.dart';
import 'package:strontianite/providers/settings_provider.dart';
import 'package:strontianite/utils/authenticated_http_client.dart';
import 'package:strontianite/utils/lyrics_http_client.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:youtube_music_explode_dart/youtube_music_explode_dart.dart';

class YtmUtils {
  static final _httpClient = AuthenticatedHttpClient();
  static final _yt = YoutubeExplode(httpClient: YoutubeHttpClient(_httpClient));
  static final _ytm = YoutubeMusicExplode(
    httpClient: YoutubeHttpClient(_httpClient),
  );
  static List<String> _lastSuggestions = List.empty();
  static String _title = 'Not playing';
  static String _artist = 'Unknown artist';
  static String _id = "";
  static String? _thumbnail;
  static String? _related;
  static bool _listening = false;
  static ValueNotifier<PlayModel>? _callback;
  static late Function(bool isLoading) _onLoaded;
  static final List<String> _history = [];
  static int _index = -1;
  static final _lyricsClient = LyricsHttpClient();
  static List<String> _upNext = [];
  static NextYoutubeModel? _nextPlayingPreload;

  static Future<List<String>> getSuggestions(String query) async {
    if (query.isEmpty) return [];
    debugPrint('Searching: $query');
    final suggestions = await _yt.search.getQuerySuggestions(query);
    _lastSuggestions = suggestions;
    return suggestions;
  }

  static List<String> getLastSuggestions() {
    return _lastSuggestions;
  }

  static Future<List<Video>> search(String query) async {
    final results = await _ytm.music.searchSongs(query);
    return results;
  }

  static Future<bool> play(
    String id,
    ValueNotifier<PlayModel> playCallback,
    Function(bool isLoading) onLoaded, {
    bool addToHistory = true,
    bool isPlayingRelated = false,
  }) async {
    _related = null;
    _callback = playCallback;
    _onLoaded = onLoaded;
    _ensureListener();

    onLoaded(true);

    if (!isPlayingRelated) {
      _upNext = [];
      _nextPlayingPreload = null;
    }

    final preload = (isPlayingRelated && _nextPlayingPreload?.id == id)
        ? _nextPlayingPreload
        : null;
    _nextPlayingPreload = null;
    _related = null;

    final cookie = container.read(settingsProvider).youtubeCookie;
    final player = audioHandler.getPlayer();

    try {
      debugPrint('Playing: $id');
      final url = 'https://music.youtube.com/watch?v=$id';
      final yt = YouTube(url, client: 'WEB_MUSIC');
      debugPrint('Created YouTube object');

      late String title;
      late String artist;
      late String artUri;
      late int length;
      final Stream? audioStream;

      if (preload == null) {
        title = await yt.title;
        artist = await yt.author;
        artUri = await yt.thumbnailUrl;
        length = await yt.length;
        final streams = await yt.streams;
        audioStream = streams.getAudioOnly(subtype: 'mp4') ?? streams.bestAudio;
        _related = await _getRelated(id);
      } else {
        debugPrint('Using preloaded data');
        title = preload.title;
        artist = preload.artist;
        artUri = preload.artUri;
        length = preload.length;
        audioStream = preload.audioStream;
        _related = preload.related;
      }

      debugPrint('Fetched metadata');

      _id = id;
      _title = title;
      _artist = artist;
      _thumbnail = artUri;

      if (audioStream == null) return false;

      final playableUrl = audioStream.url;
      debugPrint('UR:: $playableUrl');
      await player.setUrl(
        playableUrl,
        headers: {
          'Cookie': cookie,
          'User-Agent':
              'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Safari/537.36',
        },
      );
      player.play();

      audioHandler.updateMetadata(
        title: title,
        artist: artist,
        album: 'Unknown album',
        artUri: artUri,
        duration: Duration(seconds: length),
      );

      playCallback.value = PlayModel(
        title: title,
        artist: artist,
        thumbnail: artUri,
      );

      if (addToHistory) {
        if (_index < _history.length - 1) {
          _history.removeRange(_index + 1, _history.length);
        }
        _history.add(id);
        _index = _history.length - 1;
      }

      final related = _related;
      if (related != null) {
        _lazyPreload(related, id);
      }

      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    } finally {
      onLoaded(false);
    }
  }

  static Future<void> _lazyPreload(String related, String id) async {
    try {
      final preload = await _preloadNextSong(related);
      if (_id == id) _nextPlayingPreload = preload;
    } catch (e) {
      debugPrint('Failed to fetch preload: $e');
    }
  }

  static Future<NextYoutubeModel> _preloadNextSong(String id) async {
    final url = 'https://music.youtube.com/watch?v=$id';
    final yt = YouTube(url, client: 'WEB_MUSIC');
    final streams = await yt.streams;
    return NextYoutubeModel(
      id: id,
      title: await yt.title,
      artist: await yt.author,
      artUri: await yt.thumbnailUrl,
      streams: streams,
      length: await yt.length,
      related: await _getRelated(id),
      audioStream: streams.getAudioOnly(subtype: 'mp4') ?? streams.bestAudio,
    );
  }

  static Duration getDuration() {
    final player = audioHandler.getPlayer();
    return player.duration ?? Duration(seconds: 1);
  }

  static Duration getPosition() {
    final player = audioHandler.getPlayer();
    return player.position;
  }

  static String getTitle() {
    return _title;
  }

  static String getArtist() {
    return _artist;
  }

  static String? getThumbnail() {
    return _thumbnail;
  }

  static bool isPlaying() {
    final player = audioHandler.getPlayer();
    return player.playing &&
        player.processingState != ProcessingState.completed;
  }

  static void setPlaying(bool playing) {
    if (playing) {
      audioHandler.play();
    } else {
      audioHandler.pause();
    }
  }

  static Future<void> playRelated(ValueNotifier<PlayModel> callback) async {
    if (_related == null) {
      debugPrint('Related is null');
      return;
    }
    await play(_related!, callback, _onLoaded, isPlayingRelated: true);
  }

  static void _ensureListener() {
    if (_listening) return;
    _listening = true;
    audioHandler.getPlayer().processingStateStream.listen((state) {
      if (state == ProcessingState.completed && _callback != null) {
        next();
      }
    });
  }

  static Future<String?> _getRelated(String id) async {
    if (_upNext.isEmpty) {
      final response = await _httpClient.post(
        Uri.parse('https://music.youtube.com/youtubei/v1/next'),
        body: jsonEncode({
          'context': {
            'client': {
              'clientName': 'WEB_REMIX',
              'clientVersion': '1.20261031.09.00',
              'hl': 'en',
              'gl': 'US',
            },
          },
          'videoId': id,
          'playlistId': 'RDAMVM$id',
          'isAudioOnly': true,
        }),
      );

      final json = jsonDecode(response.body);

      final panel =
          json['contents']?['singleColumnMusicWatchNextResultsRenderer']?['tabbedRenderer']?['watchNextTabbedResultsRenderer']?['tabs']?[0]?['tabRenderer']?['content']?['musicQueueRenderer']?['content']?['playlistPanelRenderer'];
      final contents = (panel?['contents'] as List?) ?? [];

      final ids = contents
          .map(
            (c) =>
                (c['playlistPanelVideoRenderer'] ??
                c['playlistPanelVideoWrapperRenderer']?['primaryRenderer']?['playlistPanelVideoRenderer'])?['videoId'],
          )
          .whereType<String>()
          .where((v) => v != id)
          .toList();

      if (ids.isEmpty) return null;

      final fresh = ids.where((v) => !_history.contains(v)).toList();
      _upNext = fresh.isNotEmpty ? fresh : ids;
    }

    return _upNext.removeAt(0);
  }

  static Future<void> seekTo(double percent) async {
    final position = getDurationFromPercentage(percent);
    await audioHandler.seek(position);
  }

  static Duration getDurationFromPercentage(double percent) {
    final player = audioHandler.getPlayer();
    final position = Duration(
      microseconds:
          ((percent.clamp(0.0, 1.0)) * (player.duration?.inMicroseconds ?? 1))
              .round(),
    );
    return position;
  }

  static Future<void> previous() async {
    if (_index <= 0 || _callback == null) return;
    final target = _index - 1;
    final ok = await play(
      _history[target],
      _callback!,
      _onLoaded,
      addToHistory: false,
    );
    if (ok) _index = target;
  }

  static Future<void> next() async {
    if (_callback == null) return;
    if (_index < _history.length - 1) {
      final target = _index + 1;
      final ok = await play(_history[target], _callback!, _onLoaded);
      if (ok) _index = target;
      return;
    }
    await playRelated(_callback!);
  }

  static Future<LyricsModel?> fetchLyrics() async {
    debugPrint('Fetching lyrics for: $_id');
    final uri = Uri.parse('https://api-lyrics.simpmusic.org/v1/$_id');
    final response = await _lyricsClient.get(uri);
    final json = jsonDecode(response.body);
    if (json['success'] == true) {
      final list = json['data'] as List;
      if (list.isEmpty) return null;

      final data = list.first as Map<String, dynamic>;
      final plainLyric = data['plainLyric'];
      final syncedLyrics = data['syncedLyrics'];
      if (syncedLyrics != null) {
        return LyricsModel(lyrics: syncedLyrics, isSynced: true);
      } else {
        return LyricsModel(lyrics: plainLyric, isSynced: false);
      }
    }
    return null;
  }

  static List<SyncedLyricsModel> parseSyncedLyrics(LyricsModel lyrics) {
    final lineRegex = RegExp(r'^\[(\d{1,2}:\d{2}(?:\.\d{1,3})?)\]\s*(.*)$');

    return lyrics.lyrics
        .split(RegExp(r'\r?\n|\\n'))
        .map((l) => l.trim())
        .map((l) => lineRegex.firstMatch(l))
        .whereType<RegExpMatch>()
        .map(
          (m) => SyncedLyricsModel(
            timestamp: m.group(1)!,
            line: m.group(2)!.trim(),
          ),
        )
        .toList();
  }

  static void dispose() {
    _yt.close();
  }
}
