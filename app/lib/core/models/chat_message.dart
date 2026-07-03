/// ChatMessage domain model — maps to chat_messages partitioned table.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.content,
    required this.type,
    required this.isFlagged,
    required this.isDeleted,
    required this.createdAt,
    this.replyToId,
    this.moderationResult,
    this.metadata,
    this.authorUsername,
    this.authorAvatarUrl,
    this.authorRole,
    this.authorPremiumUntil,
    this.authorCountry,
    this.authorClub,
    this.replyToContent,
    this.replyToAuthor,
    this.reactions = const {},
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    // reactions may come as a separate aggregated map
    final rawReactions = json['reactions'] as Map<String, dynamic>? ?? {};
    final reactions = rawReactions.map(
      (k, v) => MapEntry(k, (v as num).toInt()),
    );

    return ChatMessage(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String,
      type: json['type'] as String? ?? 'text',
      replyToId: json['reply_to_id'] as String?,
      isFlagged: json['is_flagged'] as bool? ?? false,
      isDeleted: json['is_deleted'] as bool? ?? false,
      moderationResult: json['moderation_result'] as Map<String, dynamic>?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      authorUsername: json['author_username'] as String?,
      authorAvatarUrl: json['author_avatar_url'] as String?,
      authorRole: json['author_role'] as String?,
      authorPremiumUntil: json['author_premium_until'] != null
          ? DateTime.tryParse(json['author_premium_until'] as String)
          : null,
      authorCountry: json['author_country'] as String?,
      authorClub: json['author_club'] as String?,
      replyToContent: json['reply_to_content'] as String?,
      replyToAuthor: json['reply_to_author'] as String?,
      reactions: reactions,
    );
  }

  final String id;
  final String roomId;
  final String userId;
  final String content;

  /// 'text' | 'reaction' | 'system' | 'sponsored_pin' | 'shared_prediction' | 'shared_trade'
  final String type;

  final String? replyToId;

  final bool isFlagged;
  final bool isDeleted;
  final Map<String, dynamic>? moderationResult;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  // Joined from profiles (populated by repository)
  final String? authorUsername;
  final String? authorAvatarUrl;
  final String? authorRole;
  final DateTime? authorPremiumUntil;
  final String? authorCountry;
  final String? authorClub;

  /// v18.3.37 — identity truths (S94 coherence): verified comes from the
  /// role flipped by the 0142 promotion engine; premium = premium_until
  /// (the B10 lesson: never role=='premium').
  bool get authorIsVerified => authorRole == 'verified_tipster';
  bool get authorIsPremium =>
      authorPremiumUntil?.isAfter(DateTime.now()) ?? false;

  // Reply context (populated when replyToId != null)
  final String? replyToContent;
  final String? replyToAuthor;

  /// reaction → count (populated by repository from chat_reactions)
  final Map<String, int> reactions;

  bool get isText => type == 'text';
  bool get isSystem => type == 'system';
  bool get isSponsoredPin => type == 'sponsored_pin';
  bool get isSharedPrediction => type == 'shared_prediction';
  bool get isSharedTrade => type == 'shared_trade';
  bool get isRichMessage => isSharedPrediction || isSharedTrade;

  ChatMessage copyWith({
    bool? isDeleted,
    Map<String, int>? reactions,
  }) {
    return ChatMessage(
      id: id,
      roomId: roomId,
      userId: userId,
      content: content,
      type: type,
      replyToId: replyToId,
      isFlagged: isFlagged,
      isDeleted: isDeleted ?? this.isDeleted,
      moderationResult: moderationResult,
      metadata: metadata,
      createdAt: createdAt,
      authorUsername: authorUsername,
      authorAvatarUrl: authorAvatarUrl,
      authorRole: authorRole,
      authorPremiumUntil: authorPremiumUntil,
      authorCountry: authorCountry,
      authorClub: authorClub,
      replyToContent: replyToContent,
      replyToAuthor: replyToAuthor,
      reactions: reactions ?? this.reactions,
    );
  }
}

/// The 7 fixed reaction types.
class ChatReaction {
  static const List<String> all = [
    'but',
    'rouge',
    'masterclass',
    'fire',
    'scam',
    'hold',
    'wtf',
    'respect',
  ];

  static const Map<String, String> emoji = {
    'fire': '🔥',
    'but': '⚽',
    'rouge': '🟥',
    'masterclass': '🎯',
    'scam': '🚨',
    'hold': '✋',
    'wtf': '😳',
    'respect': '🤜',
  };
}

