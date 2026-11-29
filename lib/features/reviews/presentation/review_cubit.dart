import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';
import 'package:uuid/uuid.dart';

/// The draft travels with every state, so nothing the guest typed is lost.
sealed class ReviewState {
  const ReviewState({this.rating, this.comment = ''});

  /// Null until the guest picks stars.
  final int? rating;
  final String comment;

  bool get canSubmit => false;
}

final class ReviewIdle extends ReviewState {
  const ReviewIdle({super.rating, super.comment});

  @override
  bool get canSubmit => rating != null;
}

final class ReviewSubmitting extends ReviewState {
  const ReviewSubmitting({super.rating, super.comment});
}

final class ReviewSuccess extends ReviewState {
  const ReviewSuccess(this.review, {super.rating, super.comment});

  final GuestReview review;
}

final class ReviewFailure extends ReviewState {
  const ReviewFailure(this.error, {super.rating, super.comment});

  final ApiError error;

  /// The server's answer about this stay will not change by sending again.
  bool get isFinal => switch (error.code) {
    ErrorCode.checkoutNotConfirmed ||
    ErrorCode.alreadyReviewed ||
    ErrorCode.notFound => true,
    _ => false,
  };

  @override
  bool get canSubmit => !isFinal && rating != null;
}

/// One review attempt for one booking (US2). Eligibility and limits are the
/// server's; this only keeps the draft and sends it once.
final class ReviewCubit extends Cubit<ReviewState> {
  ReviewCubit({required this._reviews, required this._bookingId})
    : super(const ReviewIdle());

  final ReviewsWriteRepository _reviews;
  final String _bookingId;

  /// One key per attempt, reused by every retry (research R4).
  final String _idempotencyKey = const Uuid().v4();

  bool get _locked {
    final current = state;
    return current is ReviewSubmitting ||
        current is ReviewSuccess ||
        (current is ReviewFailure && current.isFinal);
  }

  void setRating(int rating) {
    if (_locked || rating < 1 || rating > 5) return;
    emit(ReviewIdle(rating: rating, comment: state.comment));
  }

  void setComment(String comment) {
    if (_locked || comment == state.comment) return;
    emit(ReviewIdle(rating: state.rating, comment: comment));
  }

  Future<void> submit() async {
    final rating = state.rating;
    if (!state.canSubmit || rating == null) return;
    final comment = state.comment;
    // Emitted before any await, so a second tap finds the button locked.
    emit(ReviewSubmitting(rating: rating, comment: comment));
    final text = comment.trim();
    try {
      final review = await _reviews.submit(
        bookingId: _bookingId,
        rating: rating,
        comment: text.isEmpty ? null : text,
        idempotencyKey: _idempotencyKey,
      );
      if (isClosed) return;
      emit(ReviewSuccess(review, rating: rating, comment: comment));
    } on AppFailure catch (failure) {
      if (isClosed) return;
      emit(ReviewFailure(failure.error, rating: rating, comment: comment));
    }
  }
}
