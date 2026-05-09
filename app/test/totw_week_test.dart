import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/totw_week.dart';

void main() {
  group('TotwWeekStatus', () {
    test('fromString tolerates unknown / null', () {
      expect(
        TotwWeekStatus.fromString('voting'),
        TotwWeekStatus.voting,
      );
      expect(
        TotwWeekStatus.fromString('announced'),
        TotwWeekStatus.announced,
      );
      expect(
        TotwWeekStatus.fromString('nominating'),
        TotwWeekStatus.nominating,
      );
      expect(
        TotwWeekStatus.fromString('archived'),
        TotwWeekStatus.archived,
      );
      // Unknown / null collapses to archived so the UI never accidentally
      // unlocks the voting flow on a stale read.
      expect(TotwWeekStatus.fromString(null), TotwWeekStatus.archived);
      expect(
        TotwWeekStatus.fromString('something_else'),
        TotwWeekStatus.archived,
      );
    });

    test('wire matches the SQL CHECK list (migration 0064)', () {
      expect(TotwWeekStatus.nominating.wire, 'nominating');
      expect(TotwWeekStatus.voting.wire, 'voting');
      expect(TotwWeekStatus.announced.wire, 'announced');
      expect(TotwWeekStatus.archived.wire, 'archived');
    });

    test('isVoting / isAnnounced helpers', () {
      expect(TotwWeekStatus.voting.isVoting, isTrue);
      expect(TotwWeekStatus.voting.isAnnounced, isFalse);
      expect(TotwWeekStatus.announced.isAnnounced, isTrue);
      expect(TotwWeekStatus.announced.isVoting, isFalse);
      expect(TotwWeekStatus.nominating.isVoting, isFalse);
      expect(TotwWeekStatus.archived.isAnnounced, isFalse);
    });
  });

  group('TotwWeek parsing', () {
    test('full roundtrip — voting state', () {
      final w = TotwWeek.fromJson(const {
        'week_id': 'w1',
        'year_iso': 2026,
        'week_iso': 19,
        'status': 'voting',
        'voting_open_at': '2026-05-04T00:00:00Z',
        'voting_close_at': '2026-05-07T23:59:59Z',
        'winner_announced_at': null,
        'winner_user_id': null,
      });
      expect(w.weekId, 'w1');
      expect(w.yearIso, 2026);
      expect(w.weekIso, 19);
      expect(w.status, TotwWeekStatus.voting);
      expect(w.winnerUserId, isNull);
      expect(w.votingOpenAt.year, 2026);
      expect(w.votingCloseAt.day, 7);
    });

    test('announced week carries the winner', () {
      final w = TotwWeek.fromJson(const {
        'week_id': 'w2',
        'year_iso': 2026,
        'week_iso': 18,
        'status': 'announced',
        'voting_open_at': '2026-04-27T00:00:00Z',
        'voting_close_at': '2026-04-30T23:59:59Z',
        'winner_announced_at': '2026-05-01T00:00:00Z',
        'winner_user_id': 'u-42',
      });
      expect(w.status, TotwWeekStatus.announced);
      expect(w.winnerUserId, 'u-42');
      expect(w.winnerAnnouncedAt, isNotNull);
    });

    test('isVotingOpen flips false past the close window', () {
      final past = TotwWeek.fromJson({
        'week_id': 'w3',
        'year_iso': 2020,
        'week_iso': 1,
        'status': 'voting',
        'voting_open_at': DateTime.now()
            .toUtc()
            .subtract(const Duration(days: 8))
            .toIso8601String(),
        'voting_close_at': DateTime.now()
            .toUtc()
            .subtract(const Duration(days: 1))
            .toIso8601String(),
      });
      expect(past.isVotingOpen, isFalse);
      expect(past.timeLeftToVote, Duration.zero);
    });

    test('timeLeftToVote is positive while window is open', () {
      final live = TotwWeek.fromJson({
        'week_id': 'w4',
        'year_iso': 2026,
        'week_iso': 20,
        'status': 'voting',
        'voting_open_at': DateTime.now()
            .toUtc()
            .subtract(const Duration(hours: 1))
            .toIso8601String(),
        'voting_close_at': DateTime.now()
            .toUtc()
            .add(const Duration(hours: 5))
            .toIso8601String(),
      });
      expect(live.isVotingOpen, isTrue);
      expect(live.timeLeftToVote.inMinutes, greaterThan(0));
    });
  });

  group('TotwNominee parsing', () {
    test('full payload roundtrips', () {
      final n = TotwNominee.fromJson(const {
        'position': 1,
        'tipster_id': 't-1',
        'tipster_username': 'sharp',
        'tipster_display_name': 'Sharp Pro',
        'tipster_avatar_url': 'https://cdn/avatar.png',
        'tipster_country_code': 'MA',
        'tipster_xp': 12500,
        'tipster_level': 8,
        'trust_score': 92.4,
        'picks_count_week': 14,
        'win_rate_week': 78.5,
        'total_weight': 47,
        'votes_count': 12,
      });
      expect(n.position, 1);
      expect(n.tipsterId, 't-1');
      expect(n.visibleName, 'Sharp Pro');
      expect(n.tipsterLevel, 8);
      expect(n.totalWeight, 47);
      expect(n.votesCount, 12);
      expect(n.winRateWeek, 78.5);
    });

    test('visibleName falls back to @username when displayName is empty', () {
      final n = TotwNominee.fromJson(const {
        'position': 3,
        'tipster_id': 't-3',
        'tipster_username': 'underdog',
        'tipster_display_name': '',
        'total_weight': 0,
        'votes_count': 0,
      });
      expect(n.visibleName, '@underdog');
    });

    test('missing optional numbers default safely', () {
      final n = TotwNominee.fromJson(const {
        'position': 5,
        'tipster_id': 't-5',
        'tipster_username': 'rookie',
      });
      expect(n.tipsterXp, 0);
      expect(n.tipsterLevel, 1);
      expect(n.totalWeight, 0);
      expect(n.votesCount, 0);
      expect(n.winRateWeek, isNull);
    });
  });

  group('TotwVoteResult.fromJson', () {
    test('success carries weight + close window', () {
      final r = TotwVoteResult.fromJson(const {
        'success': true,
        'week_id': 'w1',
        'tipster_id': 't-1',
        'weight': 14,
        'voting_close_at': '2026-05-07T23:59:59Z',
      });
      expect(r.success, isTrue);
      expect(r.weight, 14);
      expect(r.tipsterId, 't-1');
      expect(r.errorCode, isNull);
      expect(r.votingCloseAt!.year, 2026);
    });

    test('every documented error code roundtrips', () {
      for (final code in const [
        'NOT_AUTHENTICATED',
        'CANNOT_VOTE_SELF',
        'NO_ACTIVE_VOTE',
        'NOT_A_NOMINEE',
        'DIVISION_TOO_LOW',
      ]) {
        final r = TotwVoteResult.fromJson({'success': false, 'code': code});
        expect(r.success, isFalse, reason: '$code should fail');
        expect(r.errorCode, code);
      }
    });

    test('DIVISION_TOO_LOW carries minDivision hint', () {
      final r = TotwVoteResult.fromJson(const {
        'success': false,
        'code': 'DIVISION_TOO_LOW',
        'min_division': 'captain',
      });
      expect(r.errorCode, 'DIVISION_TOO_LOW');
      expect(r.minDivision, 'captain');
    });
  });

  group('TotwMyVote parsing', () {
    test('roundtrips a vote row', () {
      final v = TotwMyVote.fromJson(const {
        'tipster_id': 't-9',
        'weight': 8,
        'voted_at': '2026-05-05T12:34:56Z',
      });
      expect(v.tipsterId, 't-9');
      expect(v.weight, 8);
      expect(v.votedAt.year, 2026);
    });
  });
}
