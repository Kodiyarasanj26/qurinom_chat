import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/repository/chat_repository.dart';
import '../../../domain/models/message.dart';

import 'package:socket_io_client/socket_io_client.dart' as IO;
part 'chat_detail_event.dart';
part 'chat_detail_state.dart';



class ChatDetailBloc extends Bloc<ChatDetailEvent, ChatDetailState> {
  final ChatRepository _repo;
  IO.Socket? socket;
  String? currentChatId;

  ChatDetailBloc(this._repo) : super(ChatDetailInitial()) {
    on<LoadMessages>((event, emit) async {
      emit(ChatDetailLoading());
      try {
        currentChatId = event.chatId;

        final List<dynamic> raw = await _repo.getChatMessages(event.chatId);

        final List<Message> msgs = raw
            .map((m) => Message.fromMap(m as Map<String, dynamic>))
            .toList();

        _connectSocket(event.chatId);
        emit(ChatDetailLoaded(messages: msgs));
      } catch (e) {
        emit(ChatDetailError(e.toString()));
      }
    });

    on<SendMessageEvent>((event, emit) async {
      final List<Message> current = state is ChatDetailLoaded
          ? List<Message>.from((state as ChatDetailLoaded).messages)
          : [];

      final String localId = 'local-${DateTime.now().millisecondsSinceEpoch}';
      final localMsg = Message(
        id: localId,
        senderId: event.senderId,
        content: event.content,
        createdAt: DateTime.now(),
        messageType: event.messageType,
        status: 'sending',
      );

      final updatedMessages = [...current, localMsg];
      emit(ChatDetailLoaded(messages: updatedMessages));

      final payload = {
        'chatId': event.chatId,
        'senderId': event.senderId,
        'content': event.content,
        'messageType': event.messageType,
        'fileUrl': ''
      };

      try {
        if (socket != null && socket!.connected) {
          socket!.emit('sendMessage', payload);
        } else {
          final res = await _repo.sendMessage(payload);
          final serverMsg = Message.fromMap(res);

          final updatedList = updatedMessages.map((msg) {
            if (msg.id == localId) {
              return serverMsg.copyWith(status: 'sent');
            }
            return msg;
          }).toList();
          emit(ChatDetailLoaded(messages: updatedList));
        }
      } catch (e) {
        log('Failed to send message: $e');
        final updatedList = updatedMessages.map((msg) {
          if (msg.id == localId) {
            return msg.copyWith(status: 'failed');
          }
          return msg;
        }).toList();
        emit(ChatDetailLoaded(messages: updatedList));
      }
    });

    on<NewIncomingMessage>((event, emit) {
      final List<Message> current = state is ChatDetailLoaded
          ? List<Message>.from((state as ChatDetailLoaded).messages)
          : [];

      final int localIndex = current.indexWhere(
              (msg) => msg.senderId == event.message.senderId &&
              msg.content == event.message.content &&
              msg.status == 'sending'
      );

      if (localIndex != -1) {
        current[localIndex] = event.message.copyWith(status: 'sent');
        emit(ChatDetailLoaded(messages: current));
      } else {
        final updatedList = [...current, event.message];
        emit(ChatDetailLoaded(messages: updatedList));
      }
    });
  }

  void _connectSocket(String chatId) {
    if (socket != null && socket!.connected) return;
    try {
      socket = IO.io(
        'http://45.129.87.38:6065',
        <String, dynamic>{
          'transports': ['websocket'],
          'autoConnect': true,
        },
      );

      socket!.on('connect', (_) {
        log('Socket connected. Joining chat: $chatId');
        socket!.emit('join', {'chatId': chatId});
      });

      socket!.on('message', (data) {
        if (data is Map<String, dynamic>) {
          log('Incoming socket message: $data');
          final msg = Message.fromMap(data);
          add(NewIncomingMessage(msg));
        }
      });

      socket!.on('newMessage', (data) {
        if (data is Map<String, dynamic>) {
          log('Incoming socket newMessage: $data');
          final msg = Message.fromMap(data);
          add(NewIncomingMessage(msg));
        }
      });

      socket!.on('disconnect', (_) {
        log('Socket disconnected');
      });
    } catch (e) {
      log('Socket connection error: $e');
    }
  }

  @override
  Future<void> close() {
    try {
      socket?.disconnect();
      socket?.dispose();
    } catch (e) {
      log('Error closing socket: $e');
    }
    return super.close();
  }
}





