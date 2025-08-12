import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurinom_chat/data/repository/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/view_model/auth_bloc.dart';
import '../../chat_detail/widgets/chat_detail_screen.dart';
import '../view_model/chat_list_bloc.dart';
import '../../core/ui/app_loader.dart';
import '../../core/ui/app_error.dart';

class ChatListScreen extends StatefulWidget {
  static const routeName = '/chatList';
  const ChatListScreen({super.key});
  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  late final String userId;

  final AuthRepository _authRepository = AuthRepository();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString('userId') ?? '';
    print('ChatListScreen userId: $userId');

    if (mounted) {
      BlocProvider.of<ChatListBloc>(context).add(LoadChats(userId));
    }
  }
  void _handleLogout(BuildContext context) async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      final prefs = await SharedPreferences.getInstance();
      _authRepository.logout();
      BlocProvider.of<AuthBloc>(context).add(LogoutRequested());
      Navigator.of(context).pushReplacementNamed('/loginScreen');
    }
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        elevation: .5,
        backgroundColor: Colors.white,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'logout') {
                    _handleLogout(context);
                  }
                },
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.more_vert, color: Colors.black),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.black),
                        SizedBox(width: 8),
                        Text('Logout'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          title: Text('Chats', style: TextStyle(color: Colors.black))),
      body: BlocBuilder<ChatListBloc, ChatListState>(
        builder: (context, state) {
          if (state is ChatListLoading) return AppLoader();
          if (state is ChatListError) return AppError(message: state.message, onRetry: () => BlocProvider.of<ChatListBloc>(context).add(LoadChats(userId)));
          if (state is ChatListLoaded) {
            final chats = state.chats;
            return ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, idx) {
                final c = chats[idx];
                final participants = c.participants;
                print('ChatListScreen chat: ${c.id}, lastMessage: ${c.lastMessage}');
                return ListTile(
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        backgroundImage: NetworkImage(
                          c.participants.where((p) => p.id != userId).map((p) => p.profile).firstOrNull ?? 'https://placehold.co/40x40/png',
                        ),
                      ),
                      if (c.participants.any((p) => p.id != userId && p.isOnline))
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 8,
                            backgroundColor: Colors.green,
                          ),
                        ),
                    ],
                  ),
                  title: Text(c.participants.where((p) => p.id != userId).map((p) => p.name).join(', ')),
                  subtitle: Text(c.lastMessage.content ?? ''),
                  trailing: Text(
                    c.lastMessage.createdAt != null
                        ? '${c.lastMessage.createdAt!.hour}:${c.lastMessage.createdAt!.minute.toString().padLeft(2, '0')}'
                        : '',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ChatDetailScreen(
                      chatId: c.id,
                      userId: userId,
                      otherUserName: c.participants.where((p) => p.id != userId).map((p) => p.name).join(', '),
                      otherUserOnline: c.participants.any((p) => p.id != userId && p.isOnline),
                      otherUserProfilePic: c.participants.where((p) => p.id != userId).map((p) => p.profile).firstOrNull ?? '',
                    )));
                  },
                );
              },
            );
          }
          return SizedBox.shrink();
        },
      ),
    );
  }
}
