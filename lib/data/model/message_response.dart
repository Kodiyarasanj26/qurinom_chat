class MessageResponse {
  final List<Map<String, dynamic>> messages;

  MessageResponse({required this.messages});

  factory MessageResponse.fromJson(Map<String, dynamic> json) {
    final d = json['data'] ?? json;

    final list = (d is Map && d['messages'] != null)
        ? (d['messages'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList()
        : (d is List)
        ? d.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];

    return MessageResponse(messages: list);
  }
}
