import 'package:alconnect/features/notifications/presentation/services/notification_navigation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final service = NotificationNavigationService();

  test('maps connection request to network tab', () {
    expect(
      service.destinationFor({'type': 'CONNECTION_REQUEST'}),
      NotificationDestination.networkTab,
    );
  });

  test('maps post notifications to home tab', () {
    expect(
      service.destinationFor({'type': 'POST_CREATED'}),
      NotificationDestination.homeTab,
    );
    expect(
      service.destinationFor({'type': 'COMMENT'}),
      NotificationDestination.homeTab,
    );
  });

  test('maps message notification to inbox', () {
    expect(
      service.destinationFor({'type': 'MESSAGE'}),
      NotificationDestination.inbox,
    );
  });
}
