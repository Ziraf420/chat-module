import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/chat_message.dart';
import '../utils/constants.dart';

class ChatWsService {
  WebSocketChannel? _channel;

  // Callback saat pesan diterima
  void connect(Function(ChatMessage) onMessageReceived) {
    _channel = WebSocketChannel.connect(Uri.parse(AppConstants.wsBaseUrl));

    _channel!.stream.listen(
      (data) {
        final decoded = jsonDecode(data);
        final message = ChatMessage.fromJson(decoded);
        onMessageReceived(message);
      },
      onError: (error) {
        print("WebSocket Error: $error");
      },
    );
  }

  void sendMessage(ChatMessage message) {
    if (_channel != null) {
      _channel!.sink.add(jsonEncode(message.toJson()));
    }
  }

  void disconnect() {
    _channel?.sink.close();
  }
}
