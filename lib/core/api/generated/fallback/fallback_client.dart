// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/get_v1_files_attachment_id_url_response.dart';
import '../models/otp_sent.dart';
import '../models/payment_session.dart';
import '../models/post_v1_uploads_sign_response.dart';
import '../models/v1_account_password_request_body.dart';
import '../models/v1_guest_bookings_booking_id_remaining_payment_request_body.dart';
import '../models/v1_guest_bookings_start_payment_request_body.dart';
import '../models/v1_otp_send_request_body.dart';
import '../models/v1_uploads_sign_request_body.dart';

part 'fallback_client.g.dart';

@RestApi()
abstract class FallbackClient {
  factory FallbackClient(Dio dio, {String? baseUrl}) = _FallbackClient;

  /// Generate and email a 6-digit code for an existing challenge.
  ///
  /// The challenge is created first by an RPC that returns `challenge_id`:.
  /// `common_request_phone_change`, `common_request_account_deletion`,.
  /// `guest_start_cash_confirmation` (or the collector's `partner_record_cash_collection`).
  /// The caller must be the challenge's requester or its recipient. The code goes to the.
  /// **recipient's account email** through Resend, and only its hash is stored. Calling.
  /// again before `retry_after_seconds` returns 429.
  ///
  /// [xDeviceId] - Reinstall-stable device key (iOS Keychain UUID or Android ANDROID_ID) for the WhatsApp send-limit keys (S005 A8). Required for channel=whatsapp; ignored for email.
  ///
  /// [xFirebaseAppCheck] - Firebase App Check limited-use token (S005 A8). Required for channel=whatsapp; ignored for email.
  @POST('/v1/otp/send')
  Future<OtpSent> sendOtpCode({
    @Header('x-request-id') required String xRequestId,
    @Body() required V1OtpSendRequestBody body,
    @Header('X-Device-Id') String? xDeviceId,
    @Header('X-Firebase-AppCheck') String? xFirebaseAppCheck,
  });

  /// Change the password of an email account (006 U8).
  ///
  /// Verifies the current password, sets the new one, ends every other session of the.
  /// account and notifies it (account.password_changed). After 5 wrong current passwords in.
  /// 15 minutes the answer is 429 with details.retry_at. Request bodies are never logged.
  @POST('/v1/account/password')
  Future<void> changePassword({
    @Header('x-request-id') required String xRequestId,
    @Body() required V1AccountPasswordRequestBody body,
  });

  /// Create the booking from a quote and open a Kashier payment session.
  ///
  /// Calls `guest_start_booking` with the guest's own session, then creates the Kashier.
  /// session with the server-side amount. The same `idempotency_key` always returns the same.
  /// booking and session. Returning from the payment page is **not** a confirmation; the app.
  /// waits for the status notification (Realtime on `notifications`) and polls.
  /// `guest_get_booking`.
  @POST('/v1/guest/bookings/start-payment')
  Future<PaymentSession> startBookingPayment({
    @Header('x-request-id') required String xRequestId,
    @Body() required V1GuestBookingsStartPaymentRequestBody body,
  });

  /// Open a Kashier session for the remaining amount after a deposit
  @POST('/v1/guest/bookings/{bookingId}/remaining-payment')
  Future<PaymentSession> startRemainingPayment({
    @Header('x-request-id') required String xRequestId,
    @Path('bookingId') required String bookingId,
    @Body() required V1GuestBookingsBookingIdRemainingPaymentRequestBody body,
  });

  /// Get a short-lived PUT URL for a private file.
  ///
  /// Checks permission with `common_authorize_upload`. Implemented for.
  /// `verification_document` (entity_id = workspace_id, needs `workspace.manage`) and.
  /// `support_draft` (entity_id = the app's draft id, active account) and.
  /// `property_media` (entity_id = property_id, needs `properties.manage`, an archived.
  /// property is ACTION_NOT_ALLOWED; jpeg, png or webp); the other.
  /// entity types return VALIDATION_FAILED until they are built.
  /// Limits on type and size come from `app_config.upload_limits`.
  /// (image_mb 10, pdf_mb 15). Images should have EXIF removed by the app first.
  ///
  /// Upload: `PUT upload_url` with the returned `headers` and the raw file as the body.
  /// The link is valid for 15 minutes.
  ///
  /// - verification_document: pass `storage_key` to `partner_add_verification_document`;.
  ///   the link stops working once the key is attached to a document.
  /// - property_media: after the PUT the service stores the original privately and makes.
  ///   the 320 / 720 / 1440 wide WebP sizes (never enlarged); pass `storage_key` to.
  ///   `partner_add_property_media(p_property_id, p_storage_key, p_idempotency_key)`,.
  ///   which returns the photo with its `variants` and `blurhash` (null for now).
  ///   An unreadable photo is VALIDATION_FAILED; missing storage or Images binding is.
  ///   STORAGE_NOT_CONFIGURED (503).
  /// - support_draft: pass `attachment_id` in `p_attachment_ids` of.
  ///   `common_create_support_case` / `common_reply_support_case` with the same draft id.
  ///   The link stops working once the file is stored. At most `max_files` (5) stored.
  ///   files per draft; a draft never sent is deleted after 24 hours. A rejected file is.
  ///   `ATTACHMENT_REJECTED` with `details.reason` = too_large, type_not_allowed or.
  ///   too_many; an incomplete account is `PROFILE_INCOMPLETE`.
  @POST('/v1/uploads/sign')
  Future<PostV1UploadsSignResponse> signUpload({
    @Header('x-request-id') required String xRequestId,
    @Body() required V1UploadsSignRequestBody body,
  });

  /// Get a short-lived signed GET URL for a private attachment the caller may read.
  ///
  /// `common_authorize_download('attachment', id)`: an unsent draft is readable by its.
  /// uploader only; a support message file by the case opener (participant messages).
  /// and `support.handle`; damage claim evidence by the booking guest, `damage.manage`.
  /// and `support.handle`. Anything else, including a file that never arrived, is.
  /// NOT_FOUND. The link is valid for 5 minutes and every issued link is audited.
  @GET('/v1/files/{attachmentId}/url')
  Future<GetV1FilesAttachmentIdUrlResponse> getFileUrl({
    @Header('x-request-id') required String xRequestId,
    @Path('attachmentId') required String attachmentId,
  });
}
