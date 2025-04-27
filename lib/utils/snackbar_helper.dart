import 'package:flutter/material.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

class MessageType{
  static ContentType get help => ContentType.help;

  static ContentType get failure => ContentType.failure;

  static ContentType get success => ContentType.success;

  static ContentType get warning => ContentType.warning;
}


void showAwesomeSnackBar(
    BuildContext context,
    String message, {
      String title = 'Oops!',
      ContentType contentType = ContentType.failure,
      Duration duration = const Duration(milliseconds: 4000),
      String? actionLabel,
      VoidCallback? onAction,
    }) {
  final snackBar = SnackBar(
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    duration: duration,
    content: AwesomeSnackbarContent(
      title: title,
      message: message,
      contentType: contentType
    ),
    action: (actionLabel != null && onAction != null)
        ? SnackBarAction(
      label: actionLabel,
      onPressed: onAction,
      textColor: Colors.white,
    )
        : null,
  );

  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
