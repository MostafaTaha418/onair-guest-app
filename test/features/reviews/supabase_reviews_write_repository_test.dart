import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/features/reviews/data/supabase_reviews_write_repository.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

void main() {
  test('calls guest_submit_review with the contract parameters', () async {
    String? called;
    Map<String, dynamic>? sent;
    final repository = SupabaseReviewsWriteRepository(
      rpc: (fn, params) async {
        called = fn;
        sent = params;
        return {
          'rating': 4,
          'comment': null,
          'status': 'pending',
          'created_on': '2026-12-06',
        };
      },
    );

    final review = await repository.submit(
      bookingId: 'booking',
      rating: 4,
      comment: null,
      idempotencyKey: 'key',
    );

    expect(called, 'guest_submit_review');
    expect(sent, {
      'p_booking_id': 'booking',
      'p_rating': 4,
      'p_comment': null,
      'p_idempotency_key': 'key',
    });
    expect(review.status, ReviewStatus.pending);
  });

  for (final (raised, reason, expected) in [
    ('REVIEW_NOT_ALLOWED', 'already_reviewed', ErrorCode.alreadyReviewed),
    ('REVIEW_NOT_ALLOWED', 'not_completed', ErrorCode.checkoutNotConfirmed),
    ('VALIDATION_FAILED', 'comment_too_short', ErrorCode.commentTooShort),
    ('VALIDATION_FAILED', 'comment_too_long', ErrorCode.commentTooLong),
  ]) {
    test('reads the reason «$reason» of «$raised»', () async {
      final repository = SupabaseReviewsWriteRepository(
        rpc: (_, _) async => throw PostgrestException(
          message: raised,
          code: 'P0001',
          details: '{"reason":"$reason"}',
        ),
      );

      await expectLater(
        repository.submit(
          bookingId: 'booking',
          rating: 4,
          comment: 'x',
          idempotencyKey: 'key',
        ),
        throwsA(
          isA<AppFailure>().having((f) => f.error.code, 'code', expected),
        ),
      );
    });
  }

  for (final (raised, expected) in [
    ('ALREADY_REVIEWED', ErrorCode.alreadyReviewed),
    ('CHECKOUT_NOT_CONFIRMED', ErrorCode.checkoutNotConfirmed),
    ('something else', ErrorCode.internal),
  ]) {
    test('maps the raised «$raised»', () async {
      final repository = SupabaseReviewsWriteRepository(
        rpc: (_, _) async =>
            throw PostgrestException(message: raised, code: 'P0001'),
      );

      await expectLater(
        repository.submit(
          bookingId: 'booking',
          rating: 4,
          comment: 'x',
          idempotencyKey: 'key',
        ),
        throwsA(
          isA<AppFailure>().having((f) => f.error.code, 'code', expected),
        ),
      );
    });
  }
}
