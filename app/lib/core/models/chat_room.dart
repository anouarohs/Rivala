/// ChatRoom domain model — maps to chat_rooms table.
class ChatRoom {
  const ChatRoom({
    required this.id,
    required this.type,
    required this.scope,
    required this.isActive,
    required this.isArchived,
    required this.memberCount,
    required this.maxMembers,
    required this.createdAt,
    this.nameFr,
    this.nameAr,
    this.nameEn,
    this.matchId,
    this.archivedAt,
  });

  final String id;

  /// 'general' | 'country' | 'regional' | 'league' | 'transverse' | 'match' | 'event'
  final String type;

  /// Stable key e.g. 'general_fr', 'country_MA', 'league_botola', 'match:<uuid>'
  final String scope;

  final String? nameFr;
  final String? nameAr;
  final String? nameEn;

  final String? matchId;

  final bool isActive;
  final bool isArchived;
  final DateTime? archivedAt;

  final int memberCount;
  final int maxMembers;
  final DateTime createdAt;

  /// Display name in priority: FR > AR > EN > scope
  String get displayName => nameFr ?? nameAr ?? nameEn ?? scope;

  bool get isPermanent =>
      type == 'general' ||
      type == 'country' ||
      type == 'regional' ||
      type == 'league' ||
      type == 'transverse';

  bool get isMatchRoom => type == 'match';

  /// lounge_tipsters has restricted write access
  bool get isLounge => scope == 'lounge_tipsters';

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id'] as String,
      type: json['type'] as String,
      scope: json['scope'] as String? ?? '',
      nameFr: json['name_fr'] as String?,
      nameAr: json['name_ar'] as String?,
      nameEn: json['name_en'] as String?,
      matchId: json['match_id'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      isArchived: json['is_archived'] as bool? ?? false,
      archivedAt: json['archived_at'] != null
          ? DateTime.parse(json['archived_at'] as String)
          : null,
      memberCount: json['member_count'] as int? ?? 0,
      maxMembers: json['max_members'] as int? ?? 100000,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
