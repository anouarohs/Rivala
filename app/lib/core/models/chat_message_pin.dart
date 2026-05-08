enum ChatPinTier {
  pin15m(
    code: 'pin_15m',
    coinCost: 50,
    maxSlots: 3,
    duration: Duration(minutes: 15),
    titleKey: 'chat.pin.tier_15m_title',
    slotsKey: 'chat.pin.tier_15m_slots',
  ),
  pin1h(
    code: 'pin_1h',
    coinCost: 150,
    maxSlots: 2,
    duration: Duration(hours: 1),
    titleKey: 'chat.pin.tier_1h_title',
    slotsKey: 'chat.pin.tier_1h_slots',
  ),
  pin24h(
    code: 'pin_24h',
    coinCost: 1000,
    maxSlots: 1,
    duration: Duration(hours: 24),
    titleKey: 'chat.pin.tier_24h_title',
    slotsKey: 'chat.pin.tier_24h_slots',
  );

  const ChatPinTier({
    required this.code,
    required this.coinCost,
    required this.maxSlots,
    required this.duration,
    required this.titleKey,
    required this.slotsKey,
  });

  final String code;
  final int coinCost;
  final int maxSlots;
  final Duration duration;
  final String titleKey;
  final String slotsKey;

  static ChatPinTier fromCode(String code) {
    return ChatPinTier.values.firstWhere(
      (tier) => tier.code == code,
      orElse: () => ChatPinTier.pin15m,
    );
  }
}

class PinnedChatMessage {
  const PinnedChatMessage({
    required this.id,
    required this.roomId,
    required this.messageId,
    required this.messageCreatedAt,
    required this.pinnedBy,
    required this.tier,
    required this.coinCost,
    required this.pinnedAt,
    required this.expiresAt,
    required this.messageContent,
    this.messageUserId,
    this.authorUsername,
    this.authorAvatarUrl,
    this.authorRole,
    this.authorCountry,
    this.authorDivision,
  });

  factory PinnedChatMessage.fromJson(Map<String, dynamic> json) {
    return PinnedChatMessage(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      messageId: json['message_id'] as String,
      messageCreatedAt: DateTime.parse(json['message_created_at'] as String),
      pinnedBy: json['pinned_by'] as String,
      tier: ChatPinTier.fromCode(json['tier'] as String),
      coinCost: (json['coin_cost'] as num).toInt(),
      pinnedAt: DateTime.parse(json['pinned_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      messageContent: json['message_content'] as String? ?? '',
      messageUserId: json['message_user_id'] as String?,
      authorUsername: json['author_username'] as String?,
      authorAvatarUrl: json['author_avatar_url'] as String?,
      authorRole: json['author_role'] as String?,
      authorCountry: json['author_country'] as String?,
      authorDivision: json['author_division'] as String?,
    );
  }

  final String id;
  final String roomId;
  final String messageId;
  final DateTime messageCreatedAt;
  final String pinnedBy;
  final ChatPinTier tier;
  final int coinCost;
  final DateTime pinnedAt;
  final DateTime expiresAt;
  final String messageContent;
  final String? messageUserId;
  final String? authorUsername;
  final String? authorAvatarUrl;
  final String? authorRole;
  final String? authorCountry;
  final String? authorDivision;

  bool get isExpired => !expiresAt.isAfter(DateTime.now());
}

class ChatPinPurchaseResult {
  const ChatPinPurchaseResult({
    required this.pinId,
    required this.expiresAt,
    required this.balanceAfter,
    required this.coinCost,
    required this.tier,
  });

  factory ChatPinPurchaseResult.fromJson(Map<String, dynamic> json) {
    return ChatPinPurchaseResult(
      pinId: json['pin_id'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      balanceAfter: (json['balance_after'] as num).toInt(),
      coinCost: (json['coin_cost'] as num).toInt(),
      tier: ChatPinTier.fromCode(json['tier'] as String),
    );
  }

  final String pinId;
  final DateTime expiresAt;
  final int balanceAfter;
  final int coinCost;
  final ChatPinTier tier;
}

class ChatPinException implements Exception {
  const ChatPinException(this.code, [this.message]);

  final String code;
  final String? message;

  @override
  String toString() => message ?? code;
}
