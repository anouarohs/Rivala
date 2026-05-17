import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/home/data/arena_pulse_provider.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class ArenaTickerWidget extends ConsumerStatefulWidget {
  const ArenaTickerWidget({super.key});

  @override
  ConsumerState<ArenaTickerWidget> createState() => _ArenaTickerWidgetState();
}

class _ArenaTickerWidgetState extends ConsumerState<ArenaTickerWidget> {
  late ScrollController _scrollController;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScrolling();
    });
  }

  void _startScrolling() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_scrollController.hasClients) {
        final maxScrollExtent = _scrollController.position.maxScrollExtent;
        final currentPosition = _scrollController.position.pixels;

        if (currentPosition >= maxScrollExtent) {
          _scrollController.jumpTo(0);
        } else {
          _scrollController.jumpTo(currentPosition + 1);
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pulseEvents = ref.watch(arenaPulseProvider);

    return Container(
      height: 30,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        border: Border(
          top: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.1), width: 0.5),
          bottom: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.1), width: 0.5),
        ),
      ),
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final event = pulseEvents[index % pulseEvents.length];
          return _TickerItem(event: event);
        },
      ),
    );
  }
}

class _TickerItem extends StatelessWidget {
  const _TickerItem({required this.event});
  final ArenaPulseEvent event;

  @override
  Widget build(BuildContext context) {
    final isSocial = event.type == 'social' || event.type == 'win';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (event.userAvatarId != null) ...[
            _AvatarBubble(avatarId: event.userAvatarId!),
            const SizedBox(width: 8),
          ] else ...[
            Icon(_getIcon(event.type), color: _getColor(event.type), size: 10),
            const SizedBox(width: 10),
          ],
          Text(
            event.text,
            style: BrandTypography.mono(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: isSocial
                  ? AppColors.primary
                  : AppColors.foreground.withValues(alpha: 0.8),
              letterSpacing: 1,
            ).copyWith(
              shadows: isSocial
                  ? [
                      Shadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 4)
                    ]
                  : null,
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
              duration: 3.seconds, delay: isSocial ? 0.ms : 10.seconds),
        ],
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'win':
        return Icons.emoji_events;
      case 'ia':
        return Icons.psychology;
      case 'voice':
        return Icons.graphic_eq;
      case 'social':
        return Icons.person_add;
      default:
        return Icons.info_outline;
    }
  }

  Color _getColor(String type) {
    switch (type) {
      case 'win':
        return Colors.amber;
      case 'ia':
        return AppColors.primary;
      case 'voice':
        return AppColors.accent;
      case 'social':
        return AppColors.primary;
      default:
        return AppColors.mutedForeground;
    }
  }
}

class _AvatarBubble extends StatelessWidget {
  const _AvatarBubble({required this.avatarId});
  final String avatarId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3), width: 0.5),
        image: DecorationImage(
          image: AssetImage('images/avatars/$avatarId.png'),
          fit: BoxFit.cover,
          onError: (_, __) {},
        ),
      ),
      child: avatarId.isEmpty
          ? const Icon(Icons.person, size: 10, color: Colors.white24)
          : null,
    ).animate().fadeIn().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }
}
