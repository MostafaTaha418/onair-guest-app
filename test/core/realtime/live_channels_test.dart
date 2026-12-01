import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:on_air/core/realtime/notification_signal.dart';
import 'package:on_air/features/support/data/case_live_channel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Client extends Mock implements SupabaseClient {}

class _Channel extends Mock implements RealtimeChannel {}

/// 008 T054 (FR-024): the two live channels never outlive what opened them.
void main() {
  /// Topics of the channels that were created and not removed.
  late List<(String, RealtimeChannel)> live;
  late _Client client;

  setUpAll(() {
    registerFallbackValue(PostgresChangeEvent.all);
    registerFallbackValue(_Channel());
  });

  setUp(() {
    live = [];
    client = _Client();
    when(() => client.channel(any())).thenAnswer((invocation) {
      final channel = _Channel();
      when(
        () => channel.onPostgresChanges(
          event: any(named: 'event'),
          schema: any(named: 'schema'),
          table: any(named: 'table'),
          filter: any(named: 'filter'),
          callback: any(named: 'callback'),
        ),
      ).thenReturn(channel);
      when(() => channel.subscribe(any(), any())).thenReturn(channel);
      live.add((invocation.positionalArguments.single as String, channel));
      return channel;
    });
    when(() => client.removeChannel(any())).thenAnswer((invocation) async {
      // The server answers later, as a real unsubscribe does.
      await Future<void>.delayed(Duration.zero);
      live.removeWhere(
        (entry) => identical(entry.$2, invocation.positionalArguments.single),
      );
      return 'ok';
    });
  });

  List<String> topics() => [for (final entry in live) entry.$1];

  group('the guest’s notification channel', () {
    late SupabaseNotificationSignalSource source;
    setUp(() => source = SupabaseNotificationSignalSource(client));

    test('two starts at once leave one channel', () async {
      await Future.wait([source.start('u1'), source.start('u1')]);
      expect(topics(), ['guest-notifications-u1']);
    });

    test('a stop right after a start leaves none', () async {
      final started = source.start('u1');
      final stopped = source.stop();
      await Future.wait([started, stopped]);
      expect(topics(), isEmpty);
    });

    test('a start during a stop keeps the new channel', () async {
      await source.start('u1');
      final stopped = source.stop();
      final started = source.start('u2');
      await Future.wait([stopped, started]);
      expect(topics(), ['guest-notifications-u2']);
      await source.stop();
      expect(topics(), isEmpty);
    });
  });

  group('the support case channel', () {
    late SupabaseCaseLiveChannel channel;
    setUp(() => channel = SupabaseCaseLiveChannel(client));

    test('closing right after opening leaves none', () async {
      final opened = channel.open('a');
      final closed = channel.close('a');
      await Future.wait([opened, closed]);
      expect(topics(), isEmpty);
    });

    test('leaving an earlier case keeps the open one live', () async {
      await channel.open('a');
      await channel.open('b');
      await channel.close('a');
      expect(topics(), ['support-case-b']);
      await channel.close('b');
      expect(topics(), isEmpty);
    });

    test('opening the same case again keeps one channel', () async {
      await Future.wait([channel.open('a'), channel.open('a')]);
      expect(topics(), ['support-case-a']);
    });
  });
}
