part of 'chat_detail_bloc.dart';


abstract class ChatDetailEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadMessages extends ChatDetailEvent {
  final String chatId;
  LoadMessages({required this.chatId});
  @override
  List<Object?> get props => [chatId];
}

class SendMessageEvent extends ChatDetailEvent {
  final String chatId;
  final String senderId;
  final String content;
  final String messageType;
  SendMessageEvent({
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.messageType,
  });
}

class NewIncomingMessage extends ChatDetailEvent {
  final Message message;
  NewIncomingMessage(this.message);
  @override
  List<Object?> get props => [message];
}


