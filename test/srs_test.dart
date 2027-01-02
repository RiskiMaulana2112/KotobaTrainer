import 'package:flutter_test/flutter_test.dart';

import 'package:kotobatrainer/core/srs/sm2_scheduler.dart';
import 'package:kotobatrainer/core/srs/srs_rating.dart';
import 'package:kotobatrainer/core/srs/srs_scheduler.dart';
import 'package:kotobatrainer/core/srs/srs_state.dart';

void main() {
  final now = DateTime.utc(2026, 1, 2, 10, 30);
  const scheduler = Sm2Scheduler();

  SrsState reviewSince(List<SrsRating> ratings) {
    var state = scheduler.initial();
    for (final r in ratings) {
      state = scheduler.review(state: state, rating: r, now: now);
    }
    return state;
  }

  group('SrsRating mapping', () {
    test('setiap rating punya skor SM-2 yang benar', () {
      expect(SrsRating.again.quality, 0);
      expect(SrsRating.hard.quality, 3);
      expect(SrsRating.good.quality, 4);
      expect(SrsRating.easy.quality, 5);
    });

    test('hanya again yang gagal (quality < 3)', () {
      expect(SrsRating.again.isSuccessful, isFalse);
      expect(SrsRating.hard.isSuccessful, isTrue);
      expect(SrsRating.good.isSuccessful, isTrue);
      expect(SrsRating.easy.isSuccessful, isTrue);
    });

    test('same-session repeat untuk kualitas < 4 (again & hard)', () {
      // Langkah 7 SM-2: ulangi item dalam sesi yang sama sampai q >= 4.
      expect(SrsRating.again.needsSameSessionRepeat, isTrue);
      expect(SrsRating.hard.needsSameSessionRepeat, isTrue);
      expect(SrsRating.good.needsSameSessionRepeat, isFalse);
      expect(SrsRating.easy.needsSameSessionRepeat, isFalse);
    });
  });

  group('Sm2Scheduler state awal', () {
    test('ease 2.5, interval 0, repetisi 0', () {
      final s = scheduler.initial();
      expect(s.easeFactor, Sm2Scheduler.initialEaseFactor);
      expect(s.intervalDays, 0);
      expect(s.repetitions, 0);
      expect(s.lastReviewed, isNull);
      expect(s.nextReviewDue, isNull);
    });

    test('dapat dipakai lewat antarmuka SrsScheduler (modular)', () {
      const SrsScheduler srs = Sm2Scheduler();
      final s = srs.review(
        state: srs.initial(),
        rating: SrsRating.good,
        now: now,
      );
      expect(s.repetitions, 1);
      expect(s.intervalDays, 1);
    });
  });

  group('Review berhasil', () {
    test('review berhasil pertama: interval 1 hari, repetisi 1', () {
      final s = scheduler.review(
        state: scheduler.initial(),
        rating: SrsRating.good,
        now: now,
      );
      expect(s.repetitions, 1);
      expect(s.intervalDays, 1);
      expect(s.easeFactor, closeTo(2.5, 1e-9));
      expect(s.lastReviewed, now);
      expect(s.nextReviewDue, now.add(const Duration(days: 1)));
    });

    test('review berhasil kedua: interval 6 hari, repetisi 2', () {
      final state = reviewSince([SrsRating.good]); // reps 1, interval 1
      final s = scheduler.review(
        state: state,
        rating: SrsRating.good,
        now: now,
      );
      expect(s.repetitions, 2);
      expect(s.intervalDays, 6);
      expect(s.easeFactor, closeTo(2.5, 1e-9));
      expect(s.nextReviewDue, now.add(const Duration(days: 6)));
    });

    test('review berhasil berturut-turut memakai interval * ease', () {
      final s3 = reviewSince([SrsRating.good, SrsRating.good, SrsRating.good]);
      expect(s3.repetitions, 3);
      expect(s3.intervalDays, 15); // ceil(6 * 2.5)

      final s4 = scheduler.review(
        state: s3,
        rating: SrsRating.good,
        now: now,
      );
      expect(s4.repetitions, 4);
      expect(s4.intervalDays, 38); // ceil(15 * 2.5) = ceil(37.5)
      expect(s4.nextReviewDue, now.add(const Duration(days: 38)));
    });

    test('hard pada review pertama tetap berhasil, ease turun', () {
      final s = scheduler.review(
        state: scheduler.initial(),
        rating: SrsRating.hard,
        now: now,
      );
      expect(s.repetitions, 1);
      expect(s.intervalDays, 1);
      expect(s.easeFactor, closeTo(2.36, 1e-9)); // 2.5 - 0.14
    });

    test('easy pada review pertama menaikkan ease', () {
      final s = scheduler.review(
        state: scheduler.initial(),
        rating: SrsRating.easy,
        now: now,
      );
      expect(s.repetitions, 1);
      expect(s.intervalDays, 1);
      expect(s.easeFactor, closeTo(2.6, 1e-9)); // 2.5 + 0.1
    });
  });

  group('Review gagal', () {
    test('again mereset repetisi dan interval, ease turun', () {
      final mastered = reviewSince([
        SrsRating.good,
        SrsRating.good,
        SrsRating.good,
      ]); // reps 3, interval 15, ease 2.5

      final failed = scheduler.review(
        state: mastered,
        rating: SrsRating.again,
        now: now,
      );
      expect(failed.repetitions, 0);
      expect(failed.intervalDays, 1);
      expect(failed.easeFactor, closeTo(1.7, 1e-9)); // 2.5 - 0.8
      expect(failed.nextReviewDue, now.add(const Duration(days: 1)));
    });

    test('kegagalan berulang tetap reps 0 dan interval 1', () {
      var s = scheduler.review(
        state: scheduler.initial(),
        rating: SrsRating.again,
        now: now,
      );
      for (var i = 0; i < 3; i++) {
        s = scheduler.review(state: s, rating: SrsRating.again, now: now);
        expect(s.repetitions, 0);
        expect(s.intervalDays, 1);
      }
      expect(s.easeFactor, closeTo(1.3, 1e-9)); // clamp
    });
  });

  group('Transisi semua rating dari state yang sama', () {
    late SrsState baseline;
    setUp(() {
      // reps 2, interval 6, ease 2.5
      baseline = reviewSince([SrsRating.good, SrsRating.good]);
    });

    test('again', () {
      final s = scheduler.review(
        state: baseline,
        rating: SrsRating.again,
        now: now,
      );
      expect(s.repetitions, 0);
      expect(s.easeFactor, closeTo(1.7, 1e-9));
    });

    test('hard', () {
      final s = scheduler.review(
        state: baseline,
        rating: SrsRating.hard,
        now: now,
      );
      expect(s.repetitions, 3);
      expect(s.easeFactor, closeTo(2.36, 1e-9));
    });

    test('good', () {
      final s = scheduler.review(
        state: baseline,
        rating: SrsRating.good,
        now: now,
      );
      expect(s.repetitions, 3);
      expect(s.easeFactor, closeTo(2.5, 1e-9));
    });

    test('easy', () {
      final s = scheduler.review(
        state: baseline,
        rating: SrsRating.easy,
        now: now,
      );
      expect(s.repetitions, 3);
      expect(s.easeFactor, closeTo(2.6, 1e-9));
    });
  });

  group('Regresi SM-2: pembulatan ceil & urutan ease factor', () {
    test('interval pecahan dibulatkan ke atas (14.16 -> 15)', () {
      // reps 2, interval 6, ease 2.36 setelah good lalu hard.
      final state = reviewSince([SrsRating.good, SrsRating.hard]);
      expect(state.repetitions, 2);
      expect(state.intervalDays, 6);
      expect(state.easeFactor, closeTo(2.36, 1e-9));

      final s = scheduler.review(
        state: state,
        rating: SrsRating.good,
        now: now,
      );
      // ceil(6 * 2.36) = ceil(14.16) = 15. round() akan menghasilkan 14.
      expect(s.intervalDays, 15);
      expect(s.repetitions, 3);
    });

    test('interval memakai ease factor lama, bukan yang baru', () {
      // baseline: reps 2, interval 6, ease 2.5.
      final baseline = reviewSince([SrsRating.good, SrsRating.good]);

      final s = scheduler.review(
        state: baseline,
        rating: SrsRating.easy,
        now: now,
      );
      // EF lama 2.5 -> ceil(6 * 2.5) = 15.
      // Bila memakai EF baru 2.6 -> ceil(15.6) = 16 (salah).
      expect(s.intervalDays, 15);
      expect(s.easeFactor, closeTo(2.6, 1e-9));
    });

    test('sekuens rating campuran: lintasan state lengkap', () {
      final sequence = <SrsRating>[
        SrsRating.good,
        SrsRating.good,
        SrsRating.hard,
        SrsRating.easy,
        SrsRating.again,
        SrsRating.good,
      ];
      // (repetitions, intervalDays, easeFactor) setelah tiap langkah.
      final expected = <(int, int, double)>[
        (1, 1, 2.5), // good
        (2, 6, 2.5), // good
        (3, 15, 2.36), // hard
        (4, 36, 2.46), // easy: ceil(15 * 2.36) = 36
        (0, 1, 1.66), // again: reset, EF 2.46 - 0.8
        (1, 1, 1.66), // good: q=4 tidak mengubah EF
      ];

      var state = scheduler.initial();
      for (var i = 0; i < sequence.length; i++) {
        state = scheduler.review(
          state: state,
          rating: sequence[i],
          now: now,
        );
        expect(state.repetitions, expected[i].$1, reason: 'reps step $i');
        expect(state.intervalDays, expected[i].$2, reason: 'interval step $i');
        expect(
          state.easeFactor,
          closeTo(expected[i].$3, 1e-9),
          reason: 'ease step $i',
        );
      }
      expect(state.nextReviewDue, now.add(const Duration(days: 1)));
    });
  });

  group('Minimum ease factor', () {
    test('ease tidak pernah turun di bawah 1.3', () {
      var s = const SrsState(easeFactor: 1.35, intervalDays: 10, repetitions: 5);
      s = scheduler.review(state: s, rating: SrsRating.again, now: now);
      expect(s.easeFactor, 1.3);
      s = scheduler.review(state: s, rating: SrsRating.again, now: now);
      expect(s.easeFactor, 1.3);
    });
  });

  group('Perhitungan nextReviewDue', () {
    test('interval 1 dan 6 hari dihitung dari now yang diinjeksi', () {
      final s1 = scheduler.review(
        state: scheduler.initial(),
        rating: SrsRating.good,
        now: now,
      );
      expect(s1.nextReviewDue, DateTime.utc(2026, 1, 3, 10, 30));

      final s2 = scheduler.review(
        state: s1,
        rating: SrsRating.good,
        now: now,
      );
      expect(s2.nextReviewDue, DateTime.utc(2026, 1, 8, 10, 30));
    });

    test('tanpa now, memakai waktu saat ini (tidak null)', () {
      final before = DateTime.now();
      final s = scheduler.review(
        state: scheduler.initial(),
        rating: SrsRating.good,
      );
      expect(s.lastReviewed, isNotNull);
      expect(s.lastReviewed!.isBefore(before), isFalse);
      expect(s.nextReviewDue, isNotNull);
    });
  });
}
