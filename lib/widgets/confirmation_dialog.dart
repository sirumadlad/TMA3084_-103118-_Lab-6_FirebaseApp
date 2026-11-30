import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Shared confirmation prompt used before important account and data actions.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      icon: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: destructive ? const Color(0xFFFFEEEE) : const Color(0xFFE1F4F0),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          destructive ? Icons.warning_amber_rounded : Icons.help_outline_rounded,
          color: destructive ? const Color(0xFFD94B4B) : teal,
          size: 27,
        ),
      ),
      title: Text(title, textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, color: ink)),
      content: Text(message, textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF71818A), height: 1.45)),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(cancelLabel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: destructive ? const Color(0xFFD94B4B) : teal,
            foregroundColor: Colors.white,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}
