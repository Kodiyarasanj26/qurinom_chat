import 'package:flutter/material.dart';

class AppLoader extends StatelessWidget {
  final String? message;
  const AppLoader({this.message, super.key});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CircularProgressIndicator(),
        if (message != null) SizedBox(height: 8),
        if (message != null) Text(message!),
      ]),
    );
  }
}
