import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/domain/booking_details.dart';
import 'package:on_air/features/reviews/data/memory_reviews_write_repository.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';

import '../../helpers/fake_booking_backend.dart';
import '../../helpers/fake_bookings_repository.dart';

const _completed = 'b0000000-0000-4000-8000-000000000005';
const _confirmed = 'b0000000-0000-4000-8000-000000000001';

/// T012 (US2): the action and the review as `guest_get_booking` reports them,
/// and the mock server's parity with contracts V2/V3.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  CairoTime.initialize();

  late FakeBookingBackend backend;
  late MemoryReviewsWriteRepository reviews;

  setUp(() {
    backend = FakeBookingBackend();
    reviews = MemoryReviewsWriteRepository(
      bookings: backend.server,
      latency: Duration.zero,
      now: () => DateTime.utc(2026, 11, 1, 10),
    );
  });

  tearDown(() => backend.dispose());

  Future<GuestReview> submit({
    String bookingId = _completed,
    int rating = 4,
    String? comment,
    String key = 'key-1',
  }) => reviews.submit(
    bookingId: bookingId,
    rating: rating,
    comment: comment,
    idempotencyKey: key,
  );

  Future<List<String>> actions(String bookingId) async =>
      (await backend.server.getBooking(bookingId)).availableActions;

  Matcher failsWith(ErrorCode code) => throwsA(
    isA<AppFailure>().having((f) => f.error.code, 'code', code),
  );

  test('g5 shows submit_review and the booking parses the review', () {
    final details = BookingDetails.fromJson({
      ...sampleBookingDetails().toCacheJson(),
      'status': 'completed',
      'available_actions': const ['submit_review', 'contact_support'],
      'review': const {'rating': 3, 'comment': null, 'status': 'rejected'},
    });
    expect(
      BookingActionRegistry.g5().visible(details.availableActions),
      const [
        BookingActionCode.submitReview,
        BookingActionCode.contactSupport,
      ],
    );
    expect(details.review?.rating, 3);
    expect(details.review?.status, ReviewStatus.rejected);
  });

  test('only a confirmed check-out lists submit_review', () async {
    expect(await actions(_completed), contains('submit_review'));
    expect(await actions(_confirmed), isNot(contains('submit_review')));
  });

  test('a submitted review is pending and removes the action', () async {
    final review = await submit(comment: 'تمام');
    expect(review.status, ReviewStatus.pending);
    expect(review.createdOn.toString(), '2026-11-01');

    final details = await backend.server.getBooking(_completed);
    expect(details.review, review);
    expect(details.availableActions, isNot(contains('submit_review')));
    expect(details.availableActions, contains('contact_support'));
  });

  test('the same key answers with the stored review', () async {
    final first = await submit();
    expect(await submit(rating: 1), first);
    expect(reviews.stored, 1);
  });

  test('a second review is ALREADY_REVIEWED', () async {
    await submit();
    await expectLater(
      submit(key: 'key-2'),
      failsWith(ErrorCode.alreadyReviewed),
    );
  });

  test('an unfinished stay is CHECKOUT_NOT_CONFIRMED', () async {
    await expectLater(
      submit(bookingId: _confirmed),
      failsWith(ErrorCode.checkoutNotConfirmed),
    );
    expect(reviews.stored, 0);
  });

  test('an unknown booking is NOT_FOUND', () async {
    await expectLater(
      submit(bookingId: 'b0000000-0000-4000-8000-0000000000ff'),
      failsWith(ErrorCode.notFound),
    );
  });

  test('the server limits the rating and the comment', () async {
    await expectLater(
      submit(rating: 6),
      failsWith(ErrorCode.validationFailed),
    );
    await expectLater(
      submit(comment: 'ا' * 501),
      failsWith(ErrorCode.commentTooLong),
    );
    final strict = MemoryReviewsWriteRepository(
      bookings: backend.server,
      latency: Duration.zero,
      minCommentLength: 5,
    );
    await expectLater(
      strict.submit(
        bookingId: _completed,
        rating: 4,
        comment: 'ok',
        idempotencyKey: 'key-3',
      ),
      failsWith(ErrorCode.commentTooShort),
    );
    // No comment at all is always allowed.
    await submit();
  });

  test('moderation changes the status the booking reports', () async {
    await submit();
    await reviews.moderate(_completed, ReviewStatus.published);
    var details = await backend.server.getBooking(_completed);
    expect(details.review?.status, ReviewStatus.published);
    expect(details.availableActions, isNot(contains('submit_review')));

    await reviews.moderate(_completed, ReviewStatus.rejected);
    details = await backend.server.getBooking(_completed);
    expect(details.review?.status, ReviewStatus.rejected);
    expect(details.availableActions, isNot(contains('submit_review')));
  });

  test('the server may allow redoing a rejected review', () async {
    await submit();
    await reviews.moderate(
      _completed,
      ReviewStatus.rejected,
      allowResubmit: true,
    );
    expect(await actions(_completed), contains('submit_review'));

    final again = await submit(rating: 5, key: 'key-2');
    expect(again.status, ReviewStatus.pending);
    expect(await actions(_completed), isNot(contains('submit_review')));
  });
}
