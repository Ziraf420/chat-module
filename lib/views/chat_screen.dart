import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../services/shop_api_service.dart'; // Dari kodemu sebelumnya
import 'special_offer_popup.dart';
import 'direct_checkout_screen.dart';

class GroupChatScreen extends StatefulWidget {
  final String userToken;
  final String groupId;
  final String currentUserId;
  final String currentUserName;

  const GroupChatScreen({
    Key? key,
    required this.userToken,
    required this.groupId,
    required this.currentUserId,
    required this.currentUserName,
  }) : super(key: key);

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  late ChatViewModel _chatVM;
  late ShopApiService _shopApi;
  final TextEditingController _msgController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _shopApi = ShopApiService(token: widget.userToken);

    // Inisialisasi ViewModel
    _chatVM = ChatViewModel(
      currentUserId: widget.currentUserId,
      currentUserName: widget.currentUserName,
      groupId: widget.groupId,
    );
  }

  @override
  void dispose() {
    _chatVM.dispose();
    _msgController.dispose();
    super.dispose();
  }

  void _showOfferPopup() async {
    // Panggil BottomSheet untuk Special Offer
    final createdOfferId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SpecialOfferPopup(
        targetBuyerId: widget.groupId, // Lempar ke grup
        apiService: _shopApi,
      ),
    );

    // Jika berhasil bikin offer di backend Golang, kirim ke chat WebSocket!
    if (createdOfferId != null) {
      _chatVM.sendTextMessage(
        "Saya telah membuat penawaran khusus! Silakan di-checkout.",
        offerId: createdOfferId, // Sematkan ID
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text("Grup Jual Beli Ikan"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          // Gunakan ListenableBuilder untuk mendengar perubahan state dari ViewModel
          Expanded(
            child: ListenableBuilder(
              listenable: _chatVM,
              builder: (context, _) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _chatVM.messages.length,
                  itemBuilder: (context, index) {
                    final msg = _chatVM.messages[index];
                    final isMe = msg.senderId == widget.currentUserId;
                    return _buildBubble(msg, isMe);
                  },
                );
              },
            ),
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildBubble(ChatMessage msg, bool isMe) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            msg.senderName,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(top: 4),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            decoration: BoxDecoration(
              color: isMe ? Colors.blue[100] : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(msg.text),

                // Jika pesan punya OfferID, render UI Penawaran
                if (msg.offerId != null && msg.offerId!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.local_offer,
                              color: Colors.orange,
                              size: 16,
                            ),
                            SizedBox(width: 4),
                            Text(
                              "Penawaran Spesial",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 36),
                          ),
                          onPressed: () {
                            // Pindah ke halaman checkout menggunakan offerId
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DirectCheckoutScreen(
                                  offerId: msg.offerId!,
                                  apiService: _shopApi,
                                ),
                              ),
                            );
                          },
                          child: const Text("Lihat & Beli"),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(8),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(
                Icons.local_offer_outlined,
                color: Colors.orange,
              ),
              onPressed: _showOfferPopup, // Manggil fungsi popup!
            ),
            Expanded(
              child: TextField(
                controller: _msgController,
                decoration: InputDecoration(
                  hintText: "Ketik pesan...",
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: Colors.blue),
              onPressed: () {
                _chatVM.sendTextMessage(_msgController.text);
                _msgController.clear();
              },
            ),
          ],
        ),
      ),
    );
  }
}
