// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_v1_uploads_sign_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PostV1UploadsSignResponse _$PostV1UploadsSignResponseFromJson(
  Map<String, dynamic> json,
) => _PostV1UploadsSignResponse(
  uploadUrl: json['upload_url'] as String,
  storageKey: json['storage_key'] as String,
  expiresAt: DateTime.parse(json['expires_at'] as String),
  headers: Map<String, String>.from(json['headers'] as Map),
  attachmentId: json['attachment_id'] as String?,
);

Map<String, dynamic> _$PostV1UploadsSignResponseToJson(
  _PostV1UploadsSignResponse instance,
) => <String, dynamic>{
  'upload_url': instance.uploadUrl,
  'storage_key': instance.storageKey,
  'expires_at': instance.expiresAt.toIso8601String(),
  'headers': instance.headers,
  'attachment_id': instance.attachmentId,
};
