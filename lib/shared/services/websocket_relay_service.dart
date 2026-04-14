import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

class RelayWebSocketService {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;

  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  bool get isConnected => _channel != null;

  Future<void> connect(String address) async {
    await disconnect();

    try {
      final normalized = _normalizeAddress(address);
      final uri = Uri.parse(normalized);
      _channel = WebSocketChannel.connect(uri);

      _subscription = _channel!.stream.listen(
        (event) {
          if (event is String) {
            try {
              final data = jsonDecode(event);
              if (data is Map<String, dynamic>) {
                _messageController.add(data);
              }
            } catch (_) {
              // Ignore malformed frames from upstream instead of crashing.
            }
          }
        },
        onError: (_, __) {
          _channel = null;
        },
        onDone: () {
          _channel = null;
        },
        cancelOnError: true,
      );
    } catch (_) {
      _channel = null;
    }
  }

  void send(Map<String, dynamic> payload) {
    final channel = _channel;
    if (channel == null) {
      return;
    }
    channel.sink.add(jsonEncode(payload));
  }

  Future<void> disconnect() async {
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }

  String _normalizeAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.startsWith('ws://') || trimmed.startsWith('wss://')) {
      return trimmed;
    }
    return 'ws://$trimmed';
  }

  void dispose() {
    disconnect();
    _messageController.close();
  }
}
