import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// D5.029 / D5.030 - Network reachability primitive.
///
/// Wraps [Connectivity] in a Riverpod stream so any widget can react to
/// online/offline transitions without re-implementing platform plumbing.
///
/// Two providers exposed:
///
///   * [connectivityResultProvider] - raw stream of [List<ConnectivityResult>]
///   * [isOnlineProvider] - boolean derived view, true when at least one
///     active connection is available (wifi, mobile, or ethernet).
///
/// Example:
/// ```dart
/// final online = ref.watch(isOnlineProvider);
/// return online
///   ? const _LiveFeed()
///   : const OfflineBanner();
/// ```
final connectivityResultProvider =
    StreamProvider<List<ConnectivityResult>>((ref) {
  final connectivity = Connectivity();
  late StreamController<List<ConnectivityResult>> controller;
  late StreamSubscription<List<ConnectivityResult>> sub;

  controller = StreamController<List<ConnectivityResult>>(
    onListen: () async {
      try {
        final initial = await connectivity.checkConnectivity();
        if (!controller.isClosed) controller.add(initial);
      } on Exception catch (_) {
        if (!controller.isClosed) {
          controller.add(<ConnectivityResult>[ConnectivityResult.none]);
        }
      }
      sub = connectivity.onConnectivityChanged.listen(
        (event) {
          if (!controller.isClosed) controller.add(event);
        },
        onError: (_) {
          if (!controller.isClosed) {
            controller.add(<ConnectivityResult>[ConnectivityResult.none]);
          }
        },
      );
    },
    onCancel: () async {
      await sub.cancel();
    },
  );

  ref.onDispose(controller.close);
  return controller.stream;
});

/// True if any non-none connection type is reported.
final isOnlineProvider = Provider<bool>((ref) {
  final results = ref.watch(connectivityResultProvider).valueOrNull ??
      const <ConnectivityResult>[];
  return results.any(
    (r) =>
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.ethernet ||
        r == ConnectivityResult.vpn,
  );
});
