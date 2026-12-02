import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/api/generated/export.dart' hide ErrorCode;
import 'package:on_air/core/errors/api_error.dart';
import 'package:on_air/features/stay/data/supabase_stay_repository.dart';

class _NodeMock extends Fake implements FallbackClient {}

/// The server answers a wrong cash code with `{confirmed: false, error}`
/// instead of raising, so its attempt counter survives.
void main() {
  SupabaseStayRepository repositoryAnswering(Map<String, dynamic> answer) =>
      SupabaseStayRepository(
        rpc: (fn, params) async => answer,
        node: _NodeMock(),
      );

  test('a wrong cash code becomes OTP_INVALID', () async {
    final repository = repositoryAnswering({
      'confirmed': false,
      'error': 'OTP_INVALID',
    });
    await expectLater(
      repository.confirmCashPayment(
        paymentId: 'p',
        challengeId: 'c',
        code: '000000',
      ),
      throwsA(
        isA<AppFailure>().having(
          (failure) => failure.error.code,
          'code',
          ErrorCode.otpInvalid,
        ),
      ),
    );
  });

  test('a right cash code returns the receipt', () async {
    final repository = repositoryAnswering({
      'receipt': {
        'receipt_no': 'R-2026-000001',
        'collector_display_name': 'Ahmed M.',
        'confirmed_at': '2026-12-02T10:00:00Z',
      },
    });
    final receipt = await repository.confirmCashPayment(
      paymentId: 'p',
      challengeId: 'c',
      code: '123456',
    );
    expect(receipt.receiptNo, 'R-2026-000001');
  });
}
