import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:on_air/features/reviews/presentation/review_cubit.dart';
import 'package:uuid/uuid.dart';

import '../../helpers/gated_reviews_repository.dart';

const _bookingId = 'b0000000-0000-4000-8000-000000000005';

void main() {
  late GatedReviewsRepository reviews;

  setUp(() => reviews = GatedReviewsRepository());

  ReviewCubit build() => ReviewCubit(reviews: reviews, bookingId: _bookingId);

  test('«إرسال» stays disabled until a star is chosen', () async {
    final cubit = build();
    addTearDown(cubit.close);
    expect(cubit.state.rating, isNull);
    expect(cubit.state.canSubmit, isFalse);

    cubit.setComment('إقامة مريحة');
    expect(cubit.state.canSubmit, isFalse);
    await cubit.submit();
    expect(reviews.submissions, isEmpty);

    cubit.setRating(4);
    expect(cubit.state.canSubmit, isTrue);
  });

  test('a rating outside 1..5 is ignored', () {
    final cubit = build();
    addTearDown(cubit.close);
    cubit
      ..setRating(0)
      ..setRating(6);
    expect(cubit.state.rating, isNull);
  });

  blocTest<ReviewCubit, ReviewState>(
    'a double tap submits once and succeeds as pending',
    build: build,
    act: (cubit) async {
      cubit
        ..setRating(4)
        ..setComment('  إقامة مريحة  ');
      final first = cubit.submit();
      final second = cubit.submit();
      expect(cubit.state, isA<ReviewSubmitting>());
      expect(cubit.state.canSubmit, isFalse);
      reviews.succeed();
      await Future.wait([first, second]);
    },
    verify: (cubit) {
      expect(reviews.submissions, hasLength(1));
      final sent = reviews.submissions.single;
      expect(sent.bookingId, _bookingId);
      expect(sent.rating, 4);
      expect(sent.comment, 'إقامة مريحة');
      expect(Uuid.isValidUUID(fromString: sent.idempotencyKey), isTrue);
      final state = cubit.state as ReviewSuccess;
      expect(state.review.status, ReviewStatus.pending);
      expect(state.canSubmit, isFalse);
    },
  );

  blocTest<ReviewCubit, ReviewState>(
    'a blank comment is sent as no comment',
    build: build,
    act: (cubit) async {
      cubit
        ..setRating(5)
        ..setComment('   ');
      final sending = cubit.submit();
      reviews.succeed();
      await sending;
    },
    verify: (_) => expect(reviews.submissions.single.comment, isNull),
  );

  blocTest<ReviewCubit, ReviewState>(
    'nothing can be edited while sending',
    build: build,
    act: (cubit) async {
      cubit.setRating(3);
      final sending = cubit.submit();
      cubit
        ..setRating(1)
        ..setComment('later');
      expect(cubit.state.rating, 3);
      expect(cubit.state.comment, isEmpty);
      reviews.succeed();
      await sending;
    },
  );

  for (final (code, expected, canRetry) in [
    ('CHECKOUT_NOT_CONFIRMED', ErrorCode.checkoutNotConfirmed, false),
    ('ALREADY_REVIEWED', ErrorCode.alreadyReviewed, false),
    ('NOT_FOUND', ErrorCode.notFound, false),
    ('COMMENT_TOO_LONG', ErrorCode.commentTooLong, true),
    ('COMMENT_TOO_SHORT', ErrorCode.commentTooShort, true),
    ('VALIDATION_FAILED', ErrorCode.validationFailed, true),
    ('INTERNAL', ErrorCode.internal, true),
    (null, ErrorCode.network, true),
  ]) {
    blocTest<ReviewCubit, ReviewState>(
      'the server answer ${code ?? 'no connection'} is a failure',
      build: build,
      act: (cubit) async {
        cubit.setRating(2);
        final sending = cubit.submit();
        reviews.fail(code);
        await sending;
      },
      verify: (cubit) {
        final state = cubit.state as ReviewFailure;
        expect(state.error.code, expected);
        expect(state.rating, 2);
        expect(state.canSubmit, canRetry);
      },
    );
  }

  blocTest<ReviewCubit, ReviewState>(
    'a retry reuses the same key',
    build: build,
    act: (cubit) async {
      cubit.setRating(4);
      var sending = cubit.submit();
      reviews.fail();
      await sending;
      sending = cubit.submit();
      reviews.succeed();
      await sending;
    },
    verify: (cubit) {
      expect(reviews.submissions, hasLength(2));
      expect(
        reviews.submissions.last.idempotencyKey,
        reviews.submissions.first.idempotencyKey,
      );
      expect(cubit.state, isA<ReviewSuccess>());
    },
  );

  blocTest<ReviewCubit, ReviewState>(
    'editing after a retryable failure clears the message',
    build: build,
    act: (cubit) async {
      cubit.setRating(4);
      final sending = cubit.submit();
      reviews.fail('COMMENT_TOO_LONG');
      await sending;
      cubit.setComment('أقصر');
    },
    verify: (cubit) {
      expect(cubit.state, isA<ReviewIdle>());
      expect(cubit.state.comment, 'أقصر');
    },
  );

  test('leaving the screen while sending is safe', () async {
    final cubit = build()..setRating(4);
    final sending = cubit.submit();
    await cubit.close();
    reviews.succeed();
    await sending;
  });
}
