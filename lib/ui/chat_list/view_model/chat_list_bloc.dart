import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/repository/chat_repository.dart';
import '../../../domain/models/chat.dart';

part 'chat_list_event.dart';
part 'chat_list_state.dart';


class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  final ChatRepository _repo;

  ChatListBloc(this._repo) : super(ChatListInitial()) {
    on<LoadChats>((event, emit) async {
      emit(ChatListLoading());
      try {
        print('Loading chats for user: ${event.userId}');

        final chats = await _repo.getUserChats(event.userId);

        print('Loaded chats: $chats');

        emit(ChatListLoaded(chats));
      } catch (e) {
        emit(ChatListError(e.toString()));
      }
    });
  }
}


