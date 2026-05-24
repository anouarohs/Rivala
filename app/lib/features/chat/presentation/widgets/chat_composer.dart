import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// Chat composer — the bottom bar containing the message text field and
/// the round send button. Extracted from chat_room_screen.dart in
/// v18.0.12 (pure cut, no behavioural change).
///
/// Stays stateless on purpose: the controller, focus node, text-presence
/// flag, and sending flag all live in the parent State, which keeps the
/// rebuild scope narrow (only the composer row repaints on text change).
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hasText,
    required this.isSending,
    required this.onSend,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasText;
  final bool isSending;
  final VoidCallback onSend;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        12,
        8,
        12,
        8 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface2,
        border: Border(
          top: BorderSide(color: Color(0x1AFFFFFF), width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                maxLength: 500,
                maxLines: 4,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Votre message…',
                  hintStyle: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: AppColors.surface3,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  counterText: '',
                ),
                onSubmitted: (_) {
                  if (hasText && !isSending) {
                    onSend();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            ChatSendButton(
              isSending: isSending,
              hasText: hasText,
              onSend: onSend,
            ),
          ],
        ),
      ),
    );
  }
}

/// 40×40 round send button — teal when enabled, hover-grey when idle.
/// Shows a small CircularProgressIndicator while a send is in flight.
class ChatSendButton extends StatelessWidget {
  const ChatSendButton({
    super.key,
    required this.isSending,
    required this.hasText,
    required this.onSend,
  });

  final bool isSending;
  final bool hasText;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final isEnabled = hasText && !isSending;

    return GestureDetector(
      onTap: isEnabled ? onSend : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isEnabled ? AppColors.primary : AppColors.surfaceHover,
          shape: BoxShape.circle,
        ),
        child: isSending
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.background,
                ),
              )
            : Icon(
                Icons.send_rounded,
                color: isEnabled
                    ? AppColors.background
                    : AppColors.mutedForeground,
                size: 18,
              ),
      ),
    );
  }
}
