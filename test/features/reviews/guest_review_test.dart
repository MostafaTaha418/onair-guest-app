import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/time/date_only.dart';
import 'package:on_air/features/bookings/domain/booking_action.dart';
import 'package:on_air/features/bookings/domain/booking_details.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';

import '../../helpers/fake_bookings_repository.dart';

const _json = <String, dynamic>{
  'rating': 4,
  'comment': 'إقامة مريحة',
  'status': 'pending',
  'created_on': '2026-12-06',
};

BookingDetails _booking(Map<String, dynamic>? review) =>
    BookingDetails.fromJson(
      {...sampleBookingDetails().toCacheJson(), 'review': review},
    );

void main() {
  group('GuestReview', () {
    test('fromJson reads every field', () {
      final review = GuestReview.fromJson(_json);
      expect(review.rating, 4);
      expect(review.comment, 'إقامة مريحة');
      expect(review.status, ReviewStatus.pending);
      expect(review.createdOn, DateOnly(2026, 12, 6));
      expect(GuestReview.fromJson(review.toJson()), review);
    });

    test('fromJson reads every moderation status', () {
      for (final status in ReviewStatus.values) {
        final review = GuestReview.fromJson({..._json, 'status': status.name});
        expect(review.status, status);
      }
    });

    test('a null comment and an absent created_on are accepted', () {
      final review = GuestReview.fromJson(const {
        'rating': 5,
        'comment': null,
        'status': 'published',
      });
      expect(review.comment, isNull);
      expect(review.createdOn, isNull);
      expect(GuestReview.fromJson(review.toJson()), review);
    });

    test('an unknown status or an invalid rating is never guessed', () {
      for (final json in <Map<String, dynamic>>[
        {..._json, 'status': 'hidden'},
        {..._json, 'status': null},
        {..._json, 'rating': 0},
        {..._json, 'rating': 6},
        {..._json, 'rating': null},
      ]) {
        expect(GuestReview.tryFromJson(json), isNull, reason: '$json');
        expect(() => GuestReview.fromJson(json), throwsFormatException);
      }
    });
  });

  group('BookingDetails.review', () {
    test('is null when the server sends none', () {
      expect(sampleBookingDetails().review, isNull);
      expect(_booking(null).review, isNull);
    });

    test('is parsed, cached and compared', () {
      final details = _booking(_json);
      expect(details.review, GuestReview.fromJson(_json));
      expect(details.copyWithoutInstructions().review, details.review);
      expect(BookingDetails.fromJson(details.toCacheJson()), details);
      expect(details, isNot(_booking(null)));
      expect(details, isNot(_booking({..._json, 'status': 'published'})));
      expect(details.hashCode, _booking(_json).hashCode);
    });

    test('an unreadable review does not break the booking', () {
      expect(_booking({..._json, 'status': 'hidden'}).review, isNull);
    });
  });

  group('BookingActionRegistry.g5', () {
    const codes = ['submit_review', 'contact_support'];

    test('adds submit_review on top of g3', () {
      expect(BookingActionRegistry.g5().supported, {
        ...BookingActionRegistry.g3().supported,
        'submit_review',
      });
      expect(BookingActionRegistry.g5().visible(codes), const [
        BookingActionCode.submitReview,
        BookingActionCode.contactSupport,
      ]);
    });

    test('g3 still drops submit_review', () {
      expect(BookingActionRegistry.g3().visible(codes), const [
        BookingActionCode.contactSupport,
      ]);
    });
  });
}
