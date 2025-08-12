class Chat {
  final String id;
  final bool isGroupChat;
  final List<User> participants;
  final DateTime createdAt;
  final DateTime updatedAt;
  final LastMessage lastMessage;

  Chat({
    required this.id,
    required this.isGroupChat,
    required this.participants,
    required this.createdAt,
    required this.updatedAt,
    required this.lastMessage,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['_id'] as String,
      isGroupChat: json['isGroupChat'] as bool,
      participants: (json['participants'] as List<dynamic>)
          .map((p) => User.fromJson(p as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      lastMessage: LastMessage.fromJson(json['lastMessage'] as Map<String, dynamic>),
    );
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final String? profile;
  final String? phone;
  final String role;
  final String? plan;
  final DateTime? planEndDate;
  final bool isOnline;
  final Location? location;
  final List<String> fcmTokens;
  final List<PaymentHistory> paymentHistory;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.profile,
    this.phone,
    required this.role,
    this.plan,
    this.planEndDate,
    required this.isOnline,
    this.location,
    required this.fcmTokens,
    required this.paymentHistory,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      profile: json['profile'] as String?,
      phone: json['phone'] as String?,
      role: json['role'] as String,
      plan: json['plan'] as String?,
      planEndDate: json['planEndDate'] != null
          ? DateTime.parse(json['planEndDate'] as String)
          : null,
      isOnline: json['isOnline'] as bool,
      location: json['location'] != null
          ? Location.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      fcmTokens: (json['fcmTokens'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      paymentHistory: (json['paymentHistory'] as List<dynamic>?)
          ?.map((p) => PaymentHistory.fromJson(p as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}

class Location {
  final double latitude;
  final double longitude;

  Location({required this.latitude, required this.longitude});

  /// Factory constructor to create a Location instance from a JSON map.
  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}

class LastMessage {
  final String id;
  final String senderId;
  final String content;
  final String messageType;
  final String fileUrl;
  final DateTime createdAt;

  LastMessage({
    required this.id,
    required this.senderId,
    required this.content,
    required this.messageType,
    required this.fileUrl,
    required this.createdAt,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      id: json['_id'] as String,
      senderId: json['senderId'] as String,
      content: json['content'] as String,
      messageType: json['messageType'] as String,
      fileUrl: json['fileUrl'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class PaymentHistory {
  final String id;
  final String orderId;
  final double amount;
  final String currency;
  final String status;
  final DateTime paidAt;

  PaymentHistory({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.paidAt,
  });

  factory PaymentHistory.fromJson(Map<String, dynamic> json) {
    return PaymentHistory(
      id: json['_id'] as String,
      orderId: json['orderId'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      status: json['status'] as String,
      paidAt: DateTime.parse(json['paidAt'] as String),
    );
  }
}