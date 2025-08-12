import 'package:flutter/material.dart';
import '../ui/auth/widgets/login_screen.dart';
import '../ui/chat_list/widgets/chat_list_screen.dart';
import '../ui/chat_detail/widgets/chat_detail_screen.dart';

class AppRouter {
  static Route<dynamic> generate(RouteSettings settings) {
    switch (settings.name) {
      case LoginScreen.routeName:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case ChatListScreen.routeName:
        return MaterialPageRoute(builder: (_) => const ChatListScreen(), settings: settings);
      case ChatDetailScreen.routeName:
        return MaterialPageRoute(builder: (_) => const ChatDetailScreen(), settings: settings);
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }
}
