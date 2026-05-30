import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/profile/data/cosmetics_repository.dart';

void main() {
  group('Cosmetic.fromJson (v18.3.14)', () {
    Map<String, dynamic> row() => {
          'id': 'frame_gold',
          'kind': 'frame',
          'rarity': 'epic',
          'price': 15000,
          'name_fr': 'Cadre Or',
          'name_en': 'Gold Frame',
          'name_ar': 'إطار ذهبي',
          'asset_ref': 'frame_gold',
          'sort_order': 30,
        };

    test('parses catalog row + owned=false', () {
      final c = Cosmetic.fromJson(row(), owned: false);
      expect(c.id, 'frame_gold');
      expect(c.kind, 'frame');
      expect(c.rarity, 'epic');
      expect(c.price, 15000);
      expect(c.sortOrder, 30);
      expect(c.owned, isFalse);
    });

    test('owned flag is carried through', () {
      final c = Cosmetic.fromJson(row(), owned: true);
      expect(c.owned, isTrue);
    });

    test('copyWith toggles owned only', () {
      final c = Cosmetic.fromJson(row(), owned: false);
      final owned = c.copyWith(owned: true);
      expect(owned.owned, isTrue);
      expect(owned.id, c.id);
      expect(owned.price, c.price);
    });

    test('defensive defaults on a sparse row', () {
      final c = Cosmetic.fromJson({'id': 'x'}, owned: false);
      expect(c.id, 'x');
      expect(c.kind, 'frame'); // default
      expect(c.rarity, 'common'); // default
      expect(c.price, 0);
      expect(c.sortOrder, 100);
    });
  });
}
