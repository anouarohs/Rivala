import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/search/data/search_repository.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

/// S75.5 — Universal search screen.
///
/// Single search bar at the top, debounced 250ms. Results split into
/// 3 sections: tipsters, matches, users.
/// Inspired by Linear search, FotMob search, Apple Sports.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() => _query = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _query.length >= 2;
    final resultsAsync =
        hasQuery ? ref.watch(searchResultsProvider(_query)) : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _SearchBar(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: _onChanged,
              onClear: () {
                _controller.clear();
                setState(() => _query = '');
                _focusNode.requestFocus();
              },
            ),
            Expanded(
              child: !hasQuery
                  ? EmptyStateWidget(
                      icon: Icons.search_rounded,
                      title: 'search.title'.tr(),
                      subtitle: 'search.empty_recent'.tr(),
                    )
                  : resultsAsync!.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                      error: (_, __) => EmptyStateWidget(
                        icon: Icons.error_outline_rounded,
                        title: 'common.error_generic'.tr(),
                        subtitle: '',
                      ),
                      data: (results) => results.isEmpty
                          ? EmptyStateWidget(
                              icon: Icons.search_off_rounded,
                              title: 'search.no_results'.tr(),
                              subtitle: 'search.no_results_subtitle'.tr(),
                            )
                          : _ResultsList(results: results),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.foreground, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              autofocus: true,
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 15,
                fontFamily: 'Inter',
              ),
              decoration: InputDecoration(
                hintText: 'search.placeholder'.tr(),
                hintStyle: TextStyle(
                  color: AppColors.mutedForeground.withValues(alpha: 0.6),
                  fontSize: 15,
                ),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.mutedForeground, size: 20),
                suffixIcon: controller.text.isEmpty
                    ? IconButton(
                        // D1.034: voice search teaser. Shown when input is
                        // empty, snackbar tells user the feature is on the
                        // roadmap. Keeps the affordance discoverable now
                        // and primes the muscle memory for v16.
                        icon: const Icon(
                          Icons.mic_none_rounded,
                          color: AppColors.mutedForeground,
                          size: 20,
                        ),
                        tooltip: 'search.voice_tooltip'.tr(),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('search.voice_coming_soon'.tr()),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      )
                    : IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: AppColors.mutedForeground, size: 18),
                        onPressed: onClear,
                      ),
                filled: true,
                fillColor: AppColors.surface2,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: AppColors.border.withValues(alpha: 0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.results});
  final SearchResults results;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        if (results.tipsters.isNotEmpty) ...[
          _SectionHeader(label: 'search.section_tipsters'.tr()),
          ...results.tipsters.map(_TipsterTile.new),
          const SizedBox(height: 16),
        ],
        if (results.matches.isNotEmpty) ...[
          _SectionHeader(label: 'search.section_matches'.tr()),
          ...results.matches.map(_MatchTile.new),
          const SizedBox(height: 16),
        ],
        if (results.users.isNotEmpty) ...[
          _SectionHeader(label: 'search.section_users'.tr()),
          ...results.users.map(_UserTile.new),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: AppColors.mutedForeground,
          fontFamily: 'JetBrainsMono',
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _TipsterTile extends StatelessWidget {
  const _TipsterTile(this.tipster);
  final SearchTipsterResult tipster;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/explore/tipster/${tipster.userId}'),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            _Avatar(
                url: tipster.avatarUrl, name: tipster.displayName, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          tipster.displayName.isEmpty
                              ? '@${tipster.username}'
                              : tipster.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.foreground,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (tipster.isVerified) ...[
                        const SizedBox(width: 4),
                        RivalaIcons.verified(size: 14),
                      ],
                    ],
                  ),
                  Text(
                    '@${tipster.username} · ${tipster.followersCount} followers',
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 11,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ],
              ),
            ),
            if (tipster.winRateLifetime != null)
              Text(
                '${tipster.winRateLifetime!.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: AppColors.profit,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile(this.match);
  final SearchMatchResult match;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/match/${match.id}'),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            // Home logo
            _TeamLogo(url: match.homeTeamLogo, name: match.homeTeamName),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${match.homeTeamName} vs ${match.awayTeamName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (match.leagueName != null)
                    Text(
                      match.leagueName!,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (match.isLive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.loss.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${match.homeScore ?? 0}-${match.awayScore ?? 0}',
                  style: const TextStyle(
                    color: AppColors.loss,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              )
            else
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.mutedForeground, size: 18),
          ],
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile(this.user);
  final SearchUserResult user;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/profile/user/${user.userId}'),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            _Avatar(url: user.avatarUrl, name: user.displayName, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName.isEmpty
                        ? '@${user.username}'
                        : user.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '@${user.username}',
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 11,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ],
              ),
            ),
            if (user.division != null)
              Text(
                user.division!.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'JetBrainsMono',
                  letterSpacing: 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.name,
    required this.size,
    this.url,
  });
  final String? url;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.surface3,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
    if (url == null || url!.isEmpty) return fallback;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => fallback,
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}

class _TeamLogo extends StatelessWidget {
  const _TeamLogo({required this.name, this.url});
  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.surface3,
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Text(
          name.isEmpty ? '?' : name[0].toUpperCase(),
          style: const TextStyle(
              color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: url!,
      width: 32,
      height: 32,
      fit: BoxFit.contain,
      errorWidget: (_, __, ___) => const SizedBox(width: 32, height: 32),
    );
  }
}
