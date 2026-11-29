import 'package:flutter/foundation.dart';
import 'package:on_air/core/time/date_only.dart';

/// The moderation state of the guest's own review, as the server reports it.
enum ReviewStatus {
  pending,
  published,
  rejected;

  /// Null for a value this build does not know, so no state is ever guessed.
  static ReviewStatus? fromWire(String? value) => switch (value) {
    'pending' => pending,
    'published' => published,
    'rejected' => rejected,
    _ => null,
  };

  String get wire => name;
}

/// The guest's own review for one completed stay, in any moderation state
/// (data-model "GuestReview").
@immutable
final class GuestReview {
  const GuestReview({
    required this.rating,
    required this.status,
    this.comment,
    this.createdOn,
  }) : assert(rating >= 1 && rating <= 5, 'rating must be 1..5');

  factory GuestReview.fromJson(Map<String, dynamic> json) =>
      tryFromJson(json) ??
      (throw const FormatException('Invalid guest review'));

  /// Null when the status or the rating cannot be read.
  static GuestReview? tryFromJson(Map<String, dynamic> json) {
    final rating = json['rating'];
    final status = ReviewStatus.fromWire(json['status'] as String?);
    if (status == null || rating is! int || rating < 1 || rating > 5) {
      return null;
    }
    return GuestReview(
      rating: rating,
      status: status,
      comment: json['comment'] as String?,
      createdOn: DateOnly.tryParse(json['created_on'] as String?),
    );
  }

  /// Stars, 1 to 5.
  final int rating;

  /// Optional: the guest may rate without writing anything.
  final String? comment;
  final ReviewStatus status;

  /// `guest_submit_review` returns it; the `review` object inside
  /// `guest_get_booking` may omit it (contract V3).
  final DateOnly? createdOn;

  Map<String, dynamic> toJson() => {
    'rating': rating,
    'comment': comment,
    'status': status.wire,
    'created_on': createdOn?.toString(),
  };

  @override
  bool operator ==(Object other) =>
      other is GuestReview &&
      other.rating == rating &&
      other.comment == comment &&
      other.status == status &&
      other.createdOn == createdOn;

  @override
  int get hashCode => Object.hash(rating, comment, status, createdOn);
}
