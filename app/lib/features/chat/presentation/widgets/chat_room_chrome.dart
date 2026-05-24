import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Chrome surfaces of the chat room: app bar, typing indicator, and the
/// lounge restricted-mode banner. Extracted from chat_room_screen.dart
/// in v18.0.12 (pure cut, no behavioural change). All three classes are
/// rendered exclusively by ChatRoomScreen — they live together because
/// they form the "frame" around the message list.

/// AppBar with room name + live online count.
class ChatRoomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatRoomAppBar({
    super.key,
    required this.room,
    required this.onlineCount,
  });

  final ChatRoom room;
  final int onlineCount;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface2,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: AppColors.foreground,
          size: 18,
        ),
        onPressed: () => context.pop(),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.getLocalizedChatRoomName(room),
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          if (onlineCount > 0)
            Text(
              'chat.online_count'.tr(namedArgs: {'count': '$onlineCount'}),
              style: BrandTypography.mono(
                color: AppColors.primary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
        ],
      ),
      actions: const [],
    );
  }
}

/// Inline "N Rivala écrivent…" indicator shown above the composer when
/// someone in the room is typing.
class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({
    super.key,
    required this.typingUsers,
    required this.roomId,
  });

  final Set<String> typingUsers;
  final String roomId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      alignment: Alignment.centerLeft,
      child: Text(
        '${typingUsers.length} Rivala ${typingUsers.length > 1 ? 'écrivent' : 'écrit'}...',
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

/// Lock-icon banner shown at the top of lounge rooms to inform members
/// that writing is reserved to verified tipsters, sponsors, and founders.
class ChatLoungeRestrictedBanner extends StatelessWidget {
  const ChatLoungeRestrictedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.warning.withValues(alpha: 0.08),
      child: const Row(
        children: [
          Icon(Icons.lock_outline, color: AppColors.warning, size: 16),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Écriture réservée aux tipsters vérifiés, sponsors et fondateurs.',
              style: TextStyle(color: AppColors.warning, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
