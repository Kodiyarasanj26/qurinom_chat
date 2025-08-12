import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurinom_chat/data/services/api_service.dart';
import 'package:qurinom_chat/routing/router.dart';
import 'package:qurinom_chat/ui/auth/view_model/auth_bloc.dart';
import 'package:qurinom_chat/ui/chat_detail/view_model/chat_detail_bloc.dart';
import 'package:qurinom_chat/ui/chat_list/view_model/chat_list_bloc.dart';
import 'package:qurinom_chat/ui/core/theme/app_theme.dart';

import 'data/repository/auth_repository.dart';
import 'data/repository/chat_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: appBlocProviders(),
      child: MaterialApp(
        title: 'Chat Demo',
        debugShowCheckedModeBanner: false,
        theme:appTheme,
        onGenerateRoute: AppRouter.generate,
        initialRoute: '/login',
      ),
    );
  }
}

appBlocProviders() {
  return [
      BlocProvider<AuthBloc>(create: (_) => AuthBloc(AuthRepository())),
      BlocProvider<ChatListBloc>(create: (_) => ChatListBloc(ChatRepository())),
      BlocProvider<ChatDetailBloc>(create: (_) => ChatDetailBloc(ChatRepository())),
    ];
}

