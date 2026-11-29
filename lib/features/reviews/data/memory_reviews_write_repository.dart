import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/core/time/cairo_time.dart';
import 'package:on_air/features/bookings/data/mock_booking_server.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';

/// Mock-mode `guest_submit_review` (contract V2). It plays the server over the
/// [MockBookingServer] documents, so `guest_get_booking` reports the review
/// and the action list from the same data.
final class MemoryReviewsWriteRepository implements ReviewsWriteRepository {
  MemoryReviewsWriteRepository({
    required this.bookings,
    this.latency = const Duration(milliseconds: 300),
    DateTime Function()? now,
    this.maxCommentLength = 500,
    this.minCommentLength = 0,
  }) : _now = now ?? _defaultNow;

  static DateTime _defaultNow() => DateTime.now().toUtc();

  final MockBookingServer bookings;
  final Duration latency;
  final DateTime Function() _now;

  /// Stand-ins for the server's configured limits (Guest Plan §19, open).
  final int maxCommentLength;
  final int minCommentLength;

  final Map<(String, String), GuestReview> _byKey = {};

  /// How many reviews were actually stored.
  int get stored => _stored;
  var _stored = 0;

  Never _fail(String code) => throw AppFailure(ErrorMapper.fromCode(code));

  @override
  Future<GuestReview> submit({
    required String bookingId,
    required int rating,
    required String? comment,
    required String idempotencyKey,
  }) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final previous = _byKey[(bookingId, idempotencyKey)];
    if (previous != null) return previous;
    final booking = await _booking(bookingId);
    // `completed` is the mock's confirmed check-out: both sides acknowledged.
    if (booking['status'] != 'completed') _fail('CHECKOUT_NOT_CONFIRMED');
    if (!MockBookingServer.acceptsReview(booking)) _fail('ALREADY_REVIEWED');
    if (rating < 1 || rating > 5) _fail('VALIDATION_FAILED');
    final text = comment?.trim() ?? '';
    if (text.length > maxCommentLength) _fail('COMMENT_TOO_LONG');
    if (text.isNotEmpty && text.length < minCommentLength) {
      _fail('COMMENT_TOO_SHORT');
    }
    final review = GuestReview(
      rating: rating,
      comment: text.isEmpty ? null : text,
      status: ReviewStatus.pending,
      createdOn: CairoTime.today(now: _now()),
    );
    booking['review'] = review.toJson();
    booking.remove(MockBookingServer.reviewResubmitKey);
    _byKey[(bookingId, idempotencyKey)] = review;
    _stored++;
    return review;
  }

  /// Plays the Admin moderation decision and tells the guest. A rejected
  /// review may be redone only when [allowResubmit] says so.
  Future<void> moderate(
    String bookingId,
    ReviewStatus status, {
    bool allowResubmit = false,
  }) async {
    final booking = await _booking(bookingId);
    final review = booking['review'] as Map<String, dynamic>?;
    if (review == null) _fail('NOT_FOUND');
    booking['review'] = {...review, 'status': status.wire};
    booking[MockBookingServer.reviewResubmitKey] =
        status == ReviewStatus.rejected && allowResubmit;
    if (status != ReviewStatus.pending) {
      await bookings.notifyGuest(
        status == ReviewStatus.published
            ? 'review.approved'
            : 'review.rejected',
        bookingId,
      );
    }
  }

  Future<Map<String, dynamic>> _booking(String id) async =>
      (await bookings.bookings)[id] ?? _fail('NOT_FOUND');
}
