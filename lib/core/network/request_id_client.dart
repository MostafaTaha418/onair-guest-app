import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

/// Gives every Supabase request an `x-request-id`, as the Dio interceptor does
/// for the Node routes, so a request can be traced in the server logs (Guest
/// Plan §11.3).
final class RequestIdClient extends http.BaseClient {
  RequestIdClient([http.Client? inner]) : _inner = inner ?? http.Client();

  static const _uuid = Uuid();

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    // Request headers are case-insensitive, so a caller's own id is kept.
    request.headers.putIfAbsent('x-request-id', _uuid.v4);
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
