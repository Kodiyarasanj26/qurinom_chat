import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurinom_chat/ui/core/ui/app_error.dart';
import '../../../domain/models/message.dart';
import '../view_model/chat_detail_bloc.dart';
import '../../core/ui/message_bubble.dart';
import '../../core/ui/app_loader.dart';


class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final String userId;
  static const routeName = '/chatDetail';
  // You would ideally pass the other user's info here
  final String otherUserName;
  final bool otherUserOnline;
  final String otherUserProfilePic;

  const ChatDetailScreen({
    super.key,
    this.chatId = '',
    this.userId = '',
    this.otherUserName = 'Other User', // Placeholder
    this.otherUserOnline = true, // Placeholder
    this.otherUserProfilePic = 'https://placehold.co/40x40/png', // Placeholder
  });

  @override
  _ChatDetailScreenState createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BlocProvider.of<ChatDetailBloc>(context).add(LoadMessages(chatId: widget.chatId));
    });
  }

  void _retryMessage(Message message) {
    BlocProvider.of<ChatDetailBloc>(context).add(
      SendMessageEvent(
        chatId: widget.chatId,
        senderId: widget.userId,
        content: message.content,
        messageType: message.messageType,
      ),
    );
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _pickAndSendFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null && result.files.isNotEmpty) {
      final fileName = result.files.first.name;
      final fileExtension = fileName.split('.').last.toLowerCase();

      String messageType;
      if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(fileExtension)) {
        messageType = 'image';
      } else {
        messageType = 'file';
      }

      const mockImageUrl = 'https://placehold.co/200x200/png';

      BlocProvider.of<ChatDetailBloc>(context).add(
        SendMessageEvent(
          chatId: widget.chatId,
          senderId: widget.userId,
          content: mockImageUrl,
          messageType: messageType,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<ChatDetailBloc>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.otherUserName, style: const TextStyle(fontSize: 18,color: Colors.black)),
            Text(
              widget.otherUserOnline ? 'Online' : 'Offline',
              style: TextStyle(
                fontSize: 12,
                color: widget.otherUserOnline ? Colors.green : Colors.grey,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocListener<ChatDetailBloc, ChatDetailState>(
              listener: (context, state) {
                if (state is ChatDetailLoaded) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _scrollToBottom();
                  });
                }
              },
              child: BlocBuilder<ChatDetailBloc, ChatDetailState>(
                builder: (context, state) {
                  if (state is ChatDetailLoading) {
                    return const AppLoader(); // A loading indicator widget
                  }
                  if (state is ChatDetailLoaded) {
                    final messages = state.messages;
                    return ListView.builder(
                      controller: _scrollController,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final m = messages[index];
                        final isMe = m.senderId == widget.userId;
                        return MessageBubble(
                          content: m.content,
                          isMe: isMe,
                          status: m.status, // Pass the new status
                          messageType: m.messageType, // Pass the message type
                          onRetry: () => _retryMessage(m), // Pass retry function
                          timestamp: m.createdAt,
                          senderProfilePictureUrl: !isMe ? widget.otherUserProfilePic : null,
                        );
                      },
                    );
                  }
                  if (state is ChatDetailError) {
                    return AppError(message: state.message, onRetry: () {
                      bloc.add(LoadMessages(chatId: widget.chatId));
                    });
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),

              ),
              child: Row(
                children: [
                  // File picker button
                  IconButton(
                    icon: const Icon(Icons.attach_file),
                    onPressed: _pickAndSendFile,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                          hintText: 'Type a message',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(30)),
                            borderSide: BorderSide.none,
                          ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(30)),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(30)),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(30)),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          bloc.add(
                            SendMessageEvent(
                              chatId: widget.chatId,
                              senderId: widget.userId,
                              content: value.trim(),
                              messageType: 'text',
                            ),
                          );
                          _controller.clear();
                        }
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final text = _controller.text.trim();
                      if (text.isEmpty) return;
                      bloc.add(
                        SendMessageEvent(
                          chatId: widget.chatId,
                          senderId: widget.userId,
                          content: text,
                          messageType: 'text',
                        ),
                      );
                      _controller.clear();
                    },
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
