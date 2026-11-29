import 'package:on_air/features/reviews/domain/guest_review.dart';

/// Sends the guest's review of one stay (contract V2). The server decides
/// eligibility, the one-review rule and the comment limits; every method
/// throws `AppFailure` on refusal.
abstract interface class ReviewsWriteRepository {
  /// Retrying with the same [idempotencyKey] returns the stored review.
  Future<GuestReview> submit({
    required String bookingId,
    required int rating,
    required String? comment,
    required String idempotencyKey,
  });
}
