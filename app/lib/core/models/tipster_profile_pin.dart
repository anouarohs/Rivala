import 'package:flutter/foundation.dart';

/// Three content types a tipster can pin on their public profile.
/// LAW-26: the SQL CHECK in migration 0063 is the truth; this enum
/// mirrors it. Any divergence resolves through `fromString` falling
/// back to `pick` so the UI never crashes.
enum ProfilePinContentType {
  pick,
  stat,
  quote;

  static ProfilePinContentType fromString(String? value) {
    switch (value) {
      case 'stat':
        return ProfilePinContentType.stat;
      case 'quote':
        return ProfilePinContentType.quote;
      default:
        return ProfilePinContentType.pick;
    }
  }

  String get wire => name;

  /// `tipsters.pins.<suffix>.{title,placeholder}` resolves through this.
  String get i18nSuffix => name;
}

/// Stat sub-types allowed by the server. Keep in sync with the CHECK
/// list inside `set_tipster_profile_pin_v1` (`p_content_type='stat'`).
enum ProfilePinStatKind {
  winRate30d('win_rate_30d'),
  roi30d('roi_30d'),
  picksCount30d('picks_count_30d'),
  streak('streak'),
  followerCount('follower_count'),
  tipsterLevel('tipster_level');

  const ProfilePinStatKind(this.wire);
  final String wire;

  static ProfilePinStatKind? fromString(String? value) {
    for (final k in ProfilePinStatKind.values) {
      if (k.wire == value) return k;
    }
    return null;
  }
}

/// Three moderation states. Quotes start `pending` and a downstream
/// Mistral check (deferred to S75) flips them to `approved` or
/// `rejected`. Picks and stats land `approved` directly.
enum ProfilePinModerationStatus {
  pending,
  approved,
  rejected;

  static ProfilePinModerationStatus fromString(String? value) {
    switch (value) {
      case 'approved':
        return ProfilePinModerationStatus.approved;
      case 'rejected':
        return ProfilePinModerationStatus.rejected;
      default:
        return ProfilePinModerationStatus.pending;
    }
  }
}

/// Snapshot of a single pin slot on a tipster's profile.
@immutable
class TipsterProfilePin {
  const TipsterProfilePin({
    required this.id,
    required this.tipsterId,
    required this.slotIndex,
    required this.contentType,
    required this.contentData,
    required this.moderationStatus,
    this.contentId,
    this.moderationReason,
    this.moderatedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory TipsterProfilePin.fromJson(Map<String, dynamic> json) {
    return TipsterProfilePin(
      id: json['id'] as String? ?? '',
      tipsterId: json['tipster_id'] as String? ?? '',
      slotIndex: (json['slot_index'] as num?)?.toInt() ?? 1,
      contentType: ProfilePinContentType.fromString(
        json['content_type'] as String?,
      ),
      contentId: json['content_id'] as String?,
      contentData: _coerceMap(json['content_data']),
      moderationStatus: ProfilePinModerationStatus.fromString(
        json['moderation_status'] as String?,
      ),
      moderationReason: json['moderation_reason'] as String?,
      moderatedAt: _tryDate(json['moderated_at']),
      createdAt: _tryDate(json['created_at']),
      updatedAt: _tryDate(json['updated_at']),
    );
  }

  final String id;
  final String tipsterId;
  final int slotIndex;
  final ProfilePinContentType contentType;
  final String? contentId;
  final Map<String, dynamic> contentData;
  final ProfilePinModerationStatus moderationStatus;
  final String? moderationReason;
  final DateTime? moderatedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isApproved =>
      moderationStatus == ProfilePinModerationStatus.approved;

  bool get isPending =>
      moderationStatus == ProfilePinModerationStatus.pending;

  bool get isRejected =>
      moderationStatus == ProfilePinModerationStatus.rejected;

  /// Quote text when contentType is quote. Truncated server-side at 80.
  String? get quoteText =>
      contentType == ProfilePinContentType.quote
          ? contentData['text'] as String?
          : null;

  /// Stat kind when contentType is stat.
  ProfilePinStatKind? get statKind =>
      contentType == ProfilePinContentType.stat
          ? ProfilePinStatKind.fromString(contentData['kind'] as String?)
          : null;

  /// Stat value to display ("62%", "+340", etc.). Generated client-side
  /// at the stat-pick step and stored verbatim so the displayed string
  /// stays stable even if the underlying metric changes.
  String? get statValue =>
      contentType == ProfilePinContentType.stat
          ? contentData['value'] as String?
          : null;

  static Map<String, dynamic> _coerceMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return raw.cast<String, dynamic>();
    return const <String, dynamic>{};
  }

  static DateTime? _tryDate(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}

/// Result of `set_tipster_profile_pin_v1`. All error codes the RPC can
/// return are mapped to a typed value so the caller doesn't have to
/// index into a `Map<String, dynamic>` at every callsite.
@immutable
class ProfilePinResult {
  const ProfilePinResult({
    required this.success,
    this.pinId,
    this.slotIndex,
    this.contentType,
    this.moderationStatus,
    this.replaced = false,
    this.errorCode,
    this.maxLength,
  });

  factory ProfilePinResult.fromJson(Map<String, dynamic> json) {
    return ProfilePinResult(
      success: json['success'] == true,
      pinId: json['pin_id'] as String?,
      slotIndex: (json['slot_index'] as num?)?.toInt(),
      contentType: json['content_type'] is String
          ? ProfilePinContentType.fromString(json['content_type'] as String)
          : null,
      moderationStatus: json['moderation_status'] is String
          ? ProfilePinModerationStatus.fromString(
              json['moderation_status'] as String,
            )
          : null,
      replaced: json['replaced'] == true,
      errorCode: json['code'] as String?,
      maxLength: (json['max'] as num?)?.toInt(),
    );
  }

  final bool success;
  final String? pinId;
  final int? slotIndex;
  final ProfilePinContentType? contentType;
  final ProfilePinModerationStatus? moderationStatus;
  final bool replaced;
  final String? errorCode;
  final int? maxLength;
}
