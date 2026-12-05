import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:strontianite/main.dart';
import 'package:strontianite/providers/settings_provider.dart';

class HomeAssistantHandler {
  WebSocket? _socket;

  Future<void> connect() async {
    final url = container.read(settingsProvider).homeAssistantAddress;
    _socket = await WebSocket.connect(url);
  }

  Future<void> listen() async {
    if (_socket == null) {
      debugPrint('Socket is null');
      return;
    }

    int nextId = 1;
    final completers = <int, Completer>{};

    try {
      await for (final raw in _socket!) {
        if (raw is! String) {
          continue;
        }

        final msg = jsonDecode(raw) as Map<String, dynamic>;
        final type = msg['type'] as String?;

        if (type == 'auth_required') {
          final token = container.read(settingsProvider).homeAssistantToken;
          _socket!.add(jsonEncode({'type': 'auth', 'access_token': token}));
        } else if (type == 'auth_ok') {
          final statesId = nextId++;
          final statesCompleter = Completer();
          completers[statesId] = statesCompleter;

          _socket!.add(jsonEncode({'id': statesId, 'type': 'get_states'}));

          statesCompleter.future.then((resp) {
            final list = resp['results'] as List<dynamic>? ?? [];
            debugPrint('Loaded ${list.length} entities');
          });

          final subId = nextId++;
          _socket!.add(
            jsonEncode({
              'id': subId,
              'type': 'subscribe_events',
              'event_type': 'state_changed',
            }),
          );
        } else if (type == 'auth_invalid') {
          throw StateError('authentication failed: ${msg['message']}');
        } else if (type == 'result') {
          final id = msg['id'] as int?;
          if (id != null && completers.containsKey(id)) {
            completers.remove(id)!.complete(msg);
          }
        } else if (type == 'event') {}
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
