import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/chat_message_pin.dart';

void main() {
  test('pin tiers keep server contract values', () {
    expect(ChatPinTier.pin15m.code, 'pin_15m');
    expect(ChatPinTier.pin15m.coinCost, 50);
    expect(ChatPinTier.pin15m.maxSlots, 3);
    expect(ChatPinTier.pin1h.code, 'pin_1h');
    expect(ChatPinTier.pin1h.coinCost, 150);
    expect(ChatPinTier.pin1h.maxSlots, 2);
    expect(ChatPinTier.pin24h.code, 'pin_24h');
    expect(ChatPinTier.pin24h.coinCost, 1000);
    expect(ChatPinTier.pin24h.maxSlots, 1);
  });

  test('pin purchase result parses RPC payload', () {
    final result = ChatPinPurchaseResult.fromJson({
      'pin_id': '11111111-1111-4111-8111-111111111111',
      'expires_at': '2026-05-08T15:30:00.000Z',
      'balance_after': 850,
      'coin_cost': 150,
      'tier': 'pin_1h',
    });

    expect(result.pinId, '11111111-1111-4111-8111-111111111111');
    expect(result.balanceAfter, 850);
    expect(result.coinCost, 150);
    expect(result.tier, ChatPinTier.pin1h);
  });
}
