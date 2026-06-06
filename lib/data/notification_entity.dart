class NotificationEntity {
  final String? username;
  final String? userProfile;
  final String? notification;
  final bool isImage;
  final String? postImage;
  final String? createAt;

  NotificationEntity(this.username, this.userProfile, this.notification,
      this.isImage, this.postImage, this.createAt);

  static List<NotificationEntity> notifications = [
    NotificationEntity("John Doe", "profile_1.jpeg", "liked your post", true,
        "post_image_1.jpg", "2025-03-01T10:00:00Z"),
    NotificationEntity(
        "Jane Smith",
        "profile_2.jpeg",
        "commented: 'Great post!'",
        true,
        "post_image_1.jpg",
        "2025-03-01T09:45:00Z"),
    NotificationEntity("Michael Lee", "profile_1.jpeg", "shared your post",
        true, "post_image_1.jpg", "2025-03-01T09:30:00Z"),
    NotificationEntity("Emily Johnson", "profile_2.jpeg",
        "sent you a request to connect", false, null, "2025-03-01T09:15:00Z"),
    NotificationEntity(
        "David Brown",
        "profile_1.jpeg",
        "reacted ❤️ to your story",
        true,
        "post_image_5.jpg",
        "2025-03-01T09:00:00Z"),
  ];
}
