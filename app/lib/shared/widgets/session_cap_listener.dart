import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/responsible_play_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_dialog.dart';

/// D3.026 - Daily session cap listener.
///
/// Wraps the app shell. On mount, calls [ResponsiblePlayService.markSessionStart].
/// Then every 5 minutes, polls [ResponsiblePlayService.shouldShowSessionCap]
/// and surfaces a soft modal when true:
///
///   "Tu as joue 2h. Une pause ?"
///   [Continuer 30 min]   [Stop pour aujourd'hui]
///
/// Also resets the session timer on AppLifecycleState.resumed (returning
/// from background after >30min idle gives a fresh 2h budget).
class SessionCapListener extends ConsumerStatefulWidget {
  const SessionCapListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SessionCapListener> createState() => _SessionCapListenerState();
}

class _SessionCapListenerState extends ConsumerState<SessionCapListener>
    with WidgetsBindingObserver {
  Timer? _poll;
  DateTime? _lastResume;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(responsiblePlayServiceProvider).markSessionStart();
      _startPolling();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _lastResume = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      // Idle > 30 min  fresh session budget.
      final last = _lastResume;
      if (last != null && DateTime.now().difference(last).inMinutes >= 30) {
        ref.read(responsiblePlayServiceProvider).markSessionStart();
      }
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(minutes: 5), (_) async {
      if (!mounted) return;
      final svc = ref.read(responsiblePlayServiceProvider);
      if (svc.shouldShowSessionCap()) {
        await svc.markSessionWarned();
        if (!mounted) return;
        await _showSessionCapModal();
      }
    });
  }

  Future<void> _showSessionCapModal() async {
    final ok = await RivalaDialog.confirm(
      context,
      title: 'session.cap_title'.tr(),
      message: 'session.cap_message'.tr(),
      confirmLabel: 'session.cap_continue'.tr(),
      cancelLabel: 'session.cap_stop'.tr(),
    );
    if (ok != true && mounted) {
      // User chose to stop - close the app on Android, no-op on iOS
      // (iOS HIG forbids programmatic exit). Navigate to home as a soft
      // signal that we're encouraging a break.
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: AppColors.background, child: widget.child);
  }
}
