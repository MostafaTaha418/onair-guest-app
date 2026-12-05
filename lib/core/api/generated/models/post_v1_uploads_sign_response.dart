// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'post_v1_uploads_sign_response.freezed.dart';
part 'post_v1_uploads_sign_response.g.dart';

@Freezed()
abstract class PostV1UploadsSignResponse with _$PostV1UploadsSignResponse {
  const factory PostV1UploadsSignResponse({
    @JsonKey(name: 'upload_url') required String uploadUrl,

    /// Pass to partner_add_verification_document after the PUT succeeds.
    @JsonKey(name: 'storage_key') required String storageKey,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,

    /// Headers the PUT must send (content-type).
    required Map<String, String> headers,

    /// support_draft only. Pass in p_attachment_ids after the PUT succeeds.
    @JsonKey(name: 'attachment_id') String? attachmentId,
  }) = _PostV1UploadsSignResponse;

  factory PostV1UploadsSignResponse.fromJson(Map<String, Object?> json) =>
      _$PostV1UploadsSignResponseFromJson(json);
}
