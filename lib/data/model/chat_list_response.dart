class ChatListResponse {
  final List chats;

  ChatListResponse({required this.chats});

  factory ChatListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    final list = data['chats'] ?? [];
    return ChatListResponse(
      chats: List.from(list),
    );
  }
}






