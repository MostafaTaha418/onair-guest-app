import 'dart:async';

import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';

typedef ReviewSubmission = ({
  String bookingId,
  int rating,
  String? comment,
  String idempotencyKey,
});

/// A [ReviewsWriteRepository] whose submissions wait until the test answers
/// them with [succeed] or [fail].
final class GatedReviewsRepository implements ReviewsWriteRepository {
  final List<ReviewSubmission> submissions = [];
  late Completer<GuestReview> _pending;

  @override
  Future<GuestReview> submit({
    required String bookingId,
    required int rating,
    required String? comment,
    required String idempotencyKey,
  }) {
    submissions.add((
      bookingId: bookingId,
      rating: rating,
      comment: comment,
      idempotencyKey: idempotencyKey,
    ));
    return (_pending = Completer<GuestReview>()).future;
  }

  void succeed() {
    final sent = submissions.last;
    _pending.complete(
      GuestReview(
        rating: sent.rating,
        comment: sent.comment,
        status: ReviewStatus.pending,
      ),
    );
  }

  /// Fails with the server [code], or with no connection when it is null.
  void fail([String? code]) => _pending.completeError(
    AppFailure(
      code == null ? ErrorMapper.noResponse() : ErrorMapper.fromCode(code),
    ),
  );
}
