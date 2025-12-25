import 'package:flutter/material.dart';

class CommentItem extends StatelessWidget {
  final String email;
  final String text;

  CommentItem({required this.email, required this.text});

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(email), subtitle: Text(text));
  }
}
