import 'package:flutter/material.dart';
import '../theme/status_tone.dart';

/// Shows a short message at the bottom of the screen in the app's style.
void showAppMessage(
  BuildContext context,
  String message, {
  StatusTone tone = StatusTone.neutral,
}) {
  final foreground = tone.foreground(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tone.background(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(
          message,
          style: TextStyle(color: foreground, fontWeight: FontWeight.w600),
        ),
      ),
    );
}

/// Asks before a destructive action. Returns true only when the user confirms.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Keep'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(
            foregroundColor: StatusTone.danger.foreground(dialogContext),
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
