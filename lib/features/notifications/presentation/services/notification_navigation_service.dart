enum NotificationDestination {
  homeTab,
  networkTab,
  exploreTab,
  inbox,
  businessInterests,
}

class NotificationNavigationService {
  NotificationDestination destinationFor(Map<String, dynamic> data) {
    final type = (data['type'] as String?)?.toUpperCase();

    switch (type) {
      case 'CONNECTION_REQUEST':
        return NotificationDestination.networkTab;
      case 'MESSAGE':
        return NotificationDestination.inbox;
      case 'POST_CREATED':
      case 'POST_REACTION':
      case 'COMMENT':
        return NotificationDestination.homeTab;
      case 'JOB_CREATED':
      case 'JOB_APPLICATION':
        return NotificationDestination.exploreTab;
      case 'BUSINESS_INTEREST':
        return NotificationDestination.businessInterests;
      default:
        return NotificationDestination.homeTab;
    }
  }
}
