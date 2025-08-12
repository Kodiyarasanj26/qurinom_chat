part of 'chat_detail_bloc.dart';


sealed class ChatDetailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChatDetailInitial extends ChatDetailState {}
class ChatDetailLoading extends ChatDetailState {}
class ChatDetailLoaded extends ChatDetailState {
  final List<Message> messages;
  ChatDetailLoaded({required this.messages});
  @override
  List<Object?> get props => [messages];
}
class ChatDetailError extends ChatDetailState {
  final String message;
  ChatDetailError(this.message);
  @override
  List<Object?> get props => [message];
}



