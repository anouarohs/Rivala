import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:url_launcher/url_launcher.dart';

class SocialLinksBottomSheet extends StatelessWidget {
  const SocialLinksBottomSheet({
    required this.tipster,
    super.key,
    this.onDestinationTap,
    this.showSponsoredFootnote = false,
  });

  final TipsterProfile tipster;
  final ValueChanged<String>? onDestinationTap;
  final bool showSponsoredFootnote;

  @override
  Widget build(BuildContext context) {
    final links = _buildLinks();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: ArenaCard(
          level: ArenaCardLevel.heavy,
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          borderRadius: 28,
          borderColor: AppColors.borderVariant,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  tipster.displayName.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'SpaceGrotesk',
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Connect through official social channels only.',
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),
                if (links.isEmpty)
                  _EmptyLinksState(
                    tipster: tipster,
                  )
                else
                  ...links.map(
                    (link) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SocialLinkTile(
                        label: link.label,
                        handle: link.handle,
                        accentColor: link.color,
                        onTap: () async {
                          onDestinationTap?.call(link.destinationType);
                          await launchUrl(
                            link.uri,
                            mode: LaunchMode.externalApplication,
                          );
                        },
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      onDestinationTap?.call('profile');
                      context.push(
                        '/explore/tipster/${tipster.userId}',
                        extra: tipster,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: AppColors.primary.withValues(alpha: 0.24),
                      ),
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'VIEW PROFILE',
                      style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
                if (showSponsoredFootnote) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Sponsored content · Social links only · No external betting sites',
                    style: TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<_SocialLinkData> _buildLinks() {
    final links = <_SocialLinkData>[];

    if (_isValidUrl(tipster.telegramUrl)) {
      links.add(
        _SocialLinkData(
          label: 'TELEGRAM',
          handle: _displayHandle(tipster.telegramUrl!),
          uri: Uri.parse(tipster.telegramUrl!),
          destinationType: 'external_telegram',
          color: const Color(0xFF24A1DE),
        ),
      );
    }

    if (_isValidUrl(tipster.whatsappUrl)) {
      links.add(
        _SocialLinkData(
          label: 'WHATSAPP',
          handle: _displayHandle(tipster.whatsappUrl!),
          uri: Uri.parse(tipster.whatsappUrl!),
          destinationType: 'external_whatsapp',
          color: const Color(0xFF25D366),
        ),
      );
    }

    final snapHandle = tipster.snapHandle?.trim();
    if (snapHandle != null && snapHandle.isNotEmpty) {
      links.add(
        _SocialLinkData(
          label: 'SNAP',
          handle: snapHandle.startsWith('@') ? snapHandle : '@$snapHandle',
          uri: Uri.parse(
            'https://www.snapchat.com/add/${snapHandle.replaceFirst('@', '')}',
          ),
          destinationType: 'external_snap',
          color: const Color(0xFFFFFC00),
        ),
      );
    }

    return links;
  }

  bool _isValidUrl(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    return Uri.tryParse(value.trim()) != null;
  }

  String _displayHandle(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null) return value;
    final segments =
        uri.pathSegments.where((segment) => segment.isNotEmpty).toList();
    if (segments.isEmpty) return uri.host;
    return '@${segments.last}';
  }
}

class _SocialLinkTile extends StatelessWidget {
  const _SocialLinkTile({
    required this.label,
    required this.handle,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final String handle;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface2.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.24),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  label.characters.first,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'SpaceGrotesk',
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      handle,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'OPEN',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'JetBrainsMono',
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLinksState extends StatelessWidget {
  const _EmptyLinksState({required this.tipster});

  final TipsterProfile tipster;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface2.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'No public social links available yet.',
            style: TextStyle(
              color: AppColors.foreground,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "You can still view ${tipster.displayName}'s public profile and recent form.",
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialLinkData {
  const _SocialLinkData({
    required this.label,
    required this.handle,
    required this.uri,
    required this.destinationType,
    required this.color,
  });

  final String label;
  final String handle;
  final Uri uri;
  final String destinationType;
  final Color color;
}
