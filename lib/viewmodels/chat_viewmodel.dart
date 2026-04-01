import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/chat_ws_service.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatWsService _wsService = ChatWsService();
  final String currentUserId;
  final String currentUserName;
  final String groupId;

  List<ChatMessage> messages = [];

  ChatViewModel({
    required this.currentUserId,
    required this.currentUserName,
    required this.groupId,
  }) {
    // Mulai koneksi WebSocket saat ViewModel diinisialisasi
    _wsService.connect((incomingMessage) {
      // Filter agar hanya menampilkan pesan grup ini
      if (incomingMessage.groupId == groupId) {
        messages.add(incomingMessage);
        notifyListeners(); // Update UI
      }
    });
  }

  void sendTextMessage(String text, {String? offerId}) {
    if (text.trim().isEmpty) return;

    final msg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: currentUserId,
      senderName: currentUserName,
      text: text,
      offerId: offerId,
      groupId: groupId,
    );

    // Kirim ke server Golang (UI tidak langsung di-update di sini,
    // tapi menunggu broadcast balasan dari server agar tersinkronisasi)
    _wsService.sendMessage(msg);
  }

  @override
  void dispose() {
    _wsService.disconnect();
    super.dispose();
  }
}
