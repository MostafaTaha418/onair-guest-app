import 'package:on_air/app/router/routes.dart';
import 'package:on_air/features/notifications/presentation/notifications_screen.dart';

import '../test/helpers/perf_fixtures.dart';
import '../test/helpers/scroll_perf.dart';

/// 008 T048: the frame timeline for scrolling the notification feed with
/// [perfNotificationCount] notifications, loaded 30 at a time.
void main() {
  scrollPerfTest(
    'notifications',
    openList: (tester) async {
      final app = await bootSignedInMockApp(tester);
      await seedPerfNotifications(app.server);
      app.go(AppRoutes.notifications);
      await tester.pumpAndSettle();
      return verticalListIn(NotificationsScreen);
    },
  );
}
