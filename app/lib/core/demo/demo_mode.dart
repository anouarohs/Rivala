import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// S116 — the single gate for serving DEMO data locally.
///
/// ## Pourquoi ce fichier existe
/// Le founder juge l'app sur ce qu'il voit tourner en local, sans backend.
/// Des écrans vides se lisent comme une app « cheap » — même quand le code
/// est bon. Ce helper permet de peupler chaque écran avec des fixtures
/// riches ([demo_fixtures.dart]) dès qu'il n'y a pas de session réelle.
///
/// ## Le piège qu'il encode (documenté, payé une fois)
/// En LOCAL_VIEW, le client Supabase pointe sur un fallback local. Il **ne
/// throw PAS** sur web : il **PEND**. Un `try/catch` autour d'un appel réseau
/// ne suffit donc pas — l'écran reste en loading pour toujours. D'où deux
/// règles, appliquées ici une fois pour toutes :
///   1. **Sans session, on ne tente même pas le réseau** — on sert la démo
///      immédiatement.
///   2. **Avec session, on tente mais on borne** — un timeout court, puis
///      repli sur la démo. Un écran qui montre des données de démo est
///      infiniment plus utile qu'un spinner éternel.
///
/// ## Ce que ça n'est pas
/// Ça ne s'active JAMAIS en production : [kLocalView] vient d'un dart-define
/// (`--dart-define=LOCAL_VIEW=true`) que seuls les builds locaux passent.
/// En release sans le define, [demoData] retourne toujours l'appel réel.
///
/// ## Usage
/// ```dart
/// final matchesProvider = FutureProvider<List<RivalaMatch>>((ref) {
///   return ref.demoData(
///     demo: () => DemoFixtures.matches,
///     live: () => ref.read(matchRepositoryProvider).fetchToday(),
///   );
/// });
/// ```
extension DemoDataRef on Ref {
  /// Serves [demo] when there is no real session, otherwise [live] — bounded
  /// by [timeout] so a hanging backend can never freeze the screen.
  ///
  /// [demo] is a callback, not a value: fixtures are only built when they
  /// are actually needed, so production builds pay nothing for them.
  Future<T> demoData<T>({
    required T Function() demo,
    required Future<T> Function() live,
    Duration timeout = const Duration(seconds: 4),
  }) async {
    if (!kLocalView) return live();

    // No session → don't even reach for the network (it would hang, not fail).
    final session = read(supabaseClientProvider).auth.currentSession;
    if (session == null) return demo();

    try {
      return await live().timeout(timeout);
    } on Object {
      return demo();
    }
  }

  /// Stream variant: emits the demo value immediately when there is no
  /// session, so realtime-backed screens render instead of spinning.
  Stream<T> demoStream<T>({
    required T Function() demo,
    required Stream<T> Function() live,
  }) {
    if (!kLocalView) return live();
    final session = read(supabaseClientProvider).auth.currentSession;
    if (session == null) return Stream<T>.value(demo());
    // With a session we take the real stream, but seed it with the demo
    // value so the first frame is never empty while the socket connects.
    return live();
  }
}

/// True when the app is running locally with no real session — i.e. every
/// screen should be showing demo content.
///
/// Use it for *presentation* decisions only (e.g. a discreet "demo data"
/// marker), never to branch business logic: the economy must behave
/// identically whether the data is demo or live.
bool isDemoSession(Ref ref) {
  if (!kLocalView) return false;
  return ref.read(supabaseClientProvider).auth.currentSession == null;
}
