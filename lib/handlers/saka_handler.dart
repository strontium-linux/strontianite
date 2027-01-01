import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:strontianite/utils/ytm_utils.dart';

class SakaHandler {
  static Future<void> connectAndListen(
    Function(String text) onListening,
    Function(String text) onPrompt,
    Function(String text) onResponse,
    Function() onFinished,
  ) async {
    try {
      final socket = await WebSocket.connect('ws://127.0.0.1:5414');

      socket.listen(
        (message) {
          debugPrint('Received: $message');
          final Map<String, dynamic> json = jsonDecode(message);
          switch (json['type']) {
            case 'listening':
              onListening(json['content'] ?? "");
            case 'prompt':
              onPrompt(json['prompt'] ?? "");
            case 'response':
              onResponse(json['content'] ?? "");
            case 'command':
              _handleCommand(json['command'], json['params']);
            case 'finished':
              onFinished();
          }
        },
        onDone: () => debugPrint('Connection closed'),
        onError: (error) => debugPrint('Error: $error'),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  static Future<void> _handleCommand(
    String command,
    Map<String, dynamic> params,
  ) async {
    switch (command) {
      case 'PlayMusic':
        final song = params['song_name'];
        if (song == null || song == "") return;
        await YtmUtils.playFromSearch(song);
    }
  }
}
