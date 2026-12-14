
import 'package:stadium_shared/stadium_shared.dart';

class NotificationState {
  const NotificationState({
    this.notifications = const [],
    this.isLoading = true,
    this.errorMessage,
    this.isUpdating = false,
  });

  final List<VendorNotificationModel> notifications;
  final bool isLoading;
  final String? errorMessage;
  final bool isUpdating;

  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;

  NotificationState copyWith({
    List<VendorNotificationModel>? notifications,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? isUpdating,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      isUpdating: isUpdating ?? this.isUpdating,
    );
  }
}
