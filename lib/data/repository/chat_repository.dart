import 'package:dio/dio.dart';

import '../../domain/models/chat.dart';
import '../services/api_service.dart';


class ChatRepository {
  final ApiService _api = ApiService();

  Future<List<Chat>> getUserChats(String userId) async {
    // Use the provided ApiService to make the GET request
    final res = await _api.get('/chats/user-chats/$userId');
    print('API Response: ${res.data}');

    if (res.data is List) {
      return (res.data as List)
          .map((json) => Chat.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Invalid API response format: Expected a list of chats.');
    }
  }

  Future<List<Map<String, dynamic>>> getChatMessages(String chatId) async {
    try {
      final res = await _api.get('/messages/get-messagesformobile/$chatId');
      print('API Response user chat: ${res.data}');

      // The API response data is a list, so we return it directly.
      if (res.data is List) {
        return List<Map<String, dynamic>>.from(res.data);
      } else {
        // Handle cases where the API response is not a List, which would be an error.
        throw Exception('API response for chat messages was not a list.');
      }
    } on DioException catch (e) {
      // Add more specific error handling if needed
      throw Exception('Failed to get chat messages: ${e.response?.statusCode}');
    }
  }

  Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> body) async {
    final res = await _api.post('/messages/sendMessage',body: body);
    return res.data;
  }
}
