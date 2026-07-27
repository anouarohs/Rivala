import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One line of the Arena ticker (bottom of the home tab).
///
/// LAW-27 — an event carries an i18n KEY plus its named arguments, never a
/// baked sentence. The pseudo, the team, the badge, the score stay DATA: they
/// are injected at render time, so the same event reads correctly in en/fr/ar
/// without ever duplicating the payload per locale.
///
/// Rendering contract (see `shared/widgets/arena_ticker.dart`):
///   * `messageKey.tr(namedArgs: args)` resolves the line;
///   * in AR every arg is wrapped in a Unicode isolate so numbers/latin stay
///     LTR inside the RTL sentence (SPECS §8 « chiffres LTR »).
class ArenaPulseEvent {
  const ArenaPulseEvent({
    required this.messageKey,
    required this.type,
    this.args = const <String, String>{},
    this.userAvatarId,
  });

  /// Dotted i18n key, resolved at render time. Never a human sentence.
  final String messageKey;

  /// Named arguments injected into [messageKey]. Values are DATA (pseudos,
  /// team names, amounts) — they are never translated.
  final Map<String, String> args;

  /// 'win' | 'ia' | 'voice' | 'info' | 'social' — drives icon + accent.
  final String type;

  /// Bundled avatar id (`assets/images/avatars/<id>.png`), when the event has
  /// a human author. Null → the type glyph is shown instead.
  final String? userAvatarId;
}

/// Demo pulse feed. Replaced by the realtime feed once `arena_pulse` ships
/// server-side; the shape (key + args) is already the wire shape.
final arenaPulseProvider = Provider<List<ArenaPulseEvent>>((ref) {
  return const <ArenaPulseEvent>[
    ArenaPulseEvent(
      messageKey: 'home.pulse.win_coins',
      type: 'win',
      args: <String, String>{'user': 'Nasser67', 'amount': '1200'},
      userAvatarId: 'ultra_fan',
    ),
    ArenaPulseEvent(
      messageKey: 'home.pulse.ai_confidence',
      type: 'ia',
      // The percent sign travels WITH the number: a lone '%' next to an LTR
      // isolate is a neutral char and would flip side in an RTL sentence.
      args: <String, String>{'confidence': '82%', 'team': 'Botafogo'},
    ),
    ArenaPulseEvent(
      messageKey: 'home.pulse.joined_stand',
      type: 'social',
      args: <String, String>{'user': 'Zizou_MA', 'stand': 'Diamond'},
      userAvatarId: 'lion_atlas',
    ),
    ArenaPulseEvent(
      messageKey: 'home.pulse.badge_unlocked',
      type: 'win',
      args: <String, String>{'user': 'The_Wall', 'badge': 'Legend'},
      userAvatarId: 'wall_keeper',
    ),
    ArenaPulseEvent(
      messageKey: 'home.pulse.prediction_made',
      type: 'social',
      args: <String, String>{
        'user': 'Ibra_Kadabra',
        'score': '3-0',
        'competition': 'Arena Cup',
      },
      userAvatarId: 'panzer_de',
    ),
    ArenaPulseEvent(
      messageKey: 'home.pulse.voice_room_live',
      type: 'voice',
      args: <String, String>{'room': 'Ultra Fan'},
    ),
    ArenaPulseEvent(
      messageKey: 'home.pulse.app_version',
      type: 'info',
      args: <String, String>{'version': 'v1.0.0-beta.2'},
    ),
    ArenaPulseEvent(
      messageKey: 'home.pulse.top_rival',
      type: 'win',
      args: <String, String>{'user': 'Mohamed_PSG', 'rank': '1'},
      userAvatarId: 'gentleman_uk',
    ),
  ];
});
