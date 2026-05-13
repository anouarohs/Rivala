/// Push notification template definitions (S75.2).
///
/// Each template maps to a `push.*` i18n key pair (title + body).
/// The Edge Function `send-push-notification` uses these template IDs
/// to resolve localized content based on the user's `language_pref`.
///
/// Smart batching rules (enforced server-side):
/// - Max 3 notifications per hour outside live match windows.
/// - During live matches the user follows: unlimited match_goal/match_event.
/// - welcome_back: max 1 per 48h.
/// - promo: max 1 per 24h.
enum PushTemplate {
  matchStart('match_start'),
  matchGoal('match_goal'),
  matchEnd('match_end'),
  pickWon('pick_won'),
  pickLost('pick_lost'),
  streakMilestone('streak_milestone'),
  dailyBonus('daily_bonus'),
  newFollower('new_follower'),
  chatMention('chat_mention'),
  totwNominated('totw_nominated'),
  missionComplete('mission_complete'),
  coinDrop('coin_drop'),
  welcomeBack('welcome_back'),
  promo('promo');

  const PushTemplate(this.id);

  /// Template identifier used in Edge Function payloads and FCM data.
  final String id;

  /// The i18n key prefix for this template (e.g., 'push.match_start').
  String get titleKey => 'push.${id}_title';
  String get bodyKey => 'push.${id}_body';

  /// Batching domain — templates in the same domain share a rate limit.
  String get batchDomain => switch (this) {
        PushTemplate.matchStart ||
        PushTemplate.matchGoal ||
        PushTemplate.matchEnd =>
          'match',
        PushTemplate.pickWon || PushTemplate.pickLost => 'predictions',
        PushTemplate.newFollower || PushTemplate.chatMention => 'social',
        PushTemplate.dailyBonus ||
        PushTemplate.streakMilestone ||
        PushTemplate.missionComplete ||
        PushTemplate.coinDrop =>
          'rewards',
        PushTemplate.welcomeBack || PushTemplate.promo => 'marketing',
        PushTemplate.totwNominated => 'tipster',
      };

  /// Whether this template is exempt from the 3/hour rate limit
  /// (match events during live games are unlimited).
  bool get isLiveExempt => switch (this) {
        PushTemplate.matchStart ||
        PushTemplate.matchGoal ||
        PushTemplate.matchEnd =>
          true,
        _ => false,
      };

  /// Resolve template from string ID (used when parsing FCM data).
  static PushTemplate? fromId(String? id) {
    if (id == null) return null;
    return PushTemplate.values.where((t) => t.id == id).firstOrNull;
  }
}
