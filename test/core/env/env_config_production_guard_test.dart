import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:on_air/core/env/env_config.dart';

/// A production build refuses test switches, privileged keys and cleartext
/// endpoints (008 FR-033a, research R9). The mock repositories stay compiled
/// in, so this guard is what keeps them unreachable.
void main() {
  String part(String json) => base64Url.encode(utf8.encode(json));
  String jwt(String role) =>
      '${part('{"alg":"HS256"}')}.${part('{"role":"$role"}')}.signature';

  final production = {
    'FLAVOR': 'production',
    'SUPABASE_URL': 'https://example.supabase.co',
    'SUPABASE_ANON_KEY': jwt('anon'),
    'NODE_API_BASE_URL': 'https://api.example.invalid',
    'LINK_DOMAIN': 'on-air.website',
  };

  void refuses(Map<String, String> overrides) {
    expect(
      () => EnvConfig.fromMap({...production, ...overrides}),
      throwsArgumentError,
      reason: overrides.keys.join(', '),
    );
  }

  test('a valid production configuration is remote', () {
    final config = EnvConfig.fromMap(production);

    expect(config.flavor, 'production');
    expect(config.backendMode, BackendMode.remote);
  });

  test('production refuses the mock backend', () {
    refuses({'BACKEND_MODE': 'mock'});
    refuses({'BACKEND_MODE': ' mock '});
  });

  test('production refuses a secret or service-role key', () {
    refuses({
      'SUPABASE_ANON_KEY':
          'sb_'
          'secret_testBackendKey123',
    });
    refuses({
      'SUPABASE_ANON_KEY': jwt(
        'service_'
        'role',
      ),
    });
  });

  test('production refuses a cleartext endpoint', () {
    refuses({'SUPABASE_URL': 'http://example.supabase.co'});
    refuses({'NODE_API_BASE_URL': 'http://api.example.invalid'});
  });
}
