import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:on_air/core/network/request_id_client.dart';
import 'package:uuid/uuid.dart';

void main() {
  final url = Uri.parse('https://example.invalid/rest/v1/rpc/x');

  test('every Supabase request carries its own request id (FR-009)', () async {
    final ids = <String?>[];
    final client = RequestIdClient(
      MockClient((request) async {
        ids.add(request.headers['x-request-id']);
        return http.Response('{}', 200);
      }),
    );

    await client.post(url);
    await client.get(url);

    expect(ids, hasLength(2));
    expect(ids.first, isNot(ids.last));
    for (final id in ids) {
      expect(Uuid.isValidUUID(fromString: id!), isTrue);
    }
  });

  test('an id the caller set is kept', () async {
    String? sent;
    final client = RequestIdClient(
      MockClient((request) async {
        sent = request.headers['x-request-id'];
        return http.Response('{}', 200);
      }),
    );

    await client.get(url, headers: {'X-Request-Id': 'caller-id'});

    expect(sent, 'caller-id');
  });
}
