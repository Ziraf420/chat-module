class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final String? offerId;
  final String groupId;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.offerId,
    required this.groupId,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'] ?? '',
      text: json['text'] ?? '',
      offerId: json['offerId'],
      groupId: json['groupId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'offerId': offerId,
      'groupId': groupId,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}
