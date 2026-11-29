import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/core/errors/error_mapper.dart';
import 'package:on_air/features/reviews/domain/guest_review.dart';
import 'package:on_air/features/reviews/domain/reviews_write_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// `guest_submit_review` under RLS (contract V2).
final class SupabaseReviewsWriteRepository implements ReviewsWriteRepository {
  SupabaseReviewsWriteRepository({
    required Future<dynamic> Function(String fn, Map<String, dynamic> params)
    rpc,
  }) : this._(rpc);

  SupabaseReviewsWriteRepository._(this._rpc);

  final Future<dynamic> Function(String fn, Map<String, dynamic> params) _rpc;

  @override
  Future<GuestReview> submit({
    required String bookingId,
    required int rating,
    required String? comment,
    required String idempotencyKey,
  }) => _guard(() async {
    final response = await _rpc('guest_submit_review', {
      'p_booking_id': bookingId,
      'p_rating': rating,
      'p_comment': comment,
      'p_idempotency_key': idempotencyKey,
    });
    return GuestReview.fromJson(
      Map<String, dynamic>.from(response! as Map),
    );
  });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (error) {
      final code = [error.message, ?error.code].firstWhere(
        ErrorMapper.hasCode,
        orElse: () => 'INTERNAL',
      );
      throw AppFailure(ErrorMapper.fromCode(code));
    } on SocketException {
      throw AppFailure(ErrorMapper.noResponse());
    } on TimeoutException {
      throw AppFailure(ErrorMapper.noResponse());
    } on http.ClientException {
      throw AppFailure(ErrorMapper.noResponse());
    } on AppFailure {
      rethrow;
    } on Object {
      throw AppFailure(ErrorMapper.fromCode('INTERNAL'));
    }
  }
}
