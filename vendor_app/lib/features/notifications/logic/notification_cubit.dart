
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/notification_repository.dart';
import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this._repository)
      : super(const NotificationState()) {
    _subscription = _repository.watchNotifications().listen(
      (notifications) {
        emit(
          state.copyWith(
            notifications: notifications,
            isLoading: false,
            clearError: true,
          ),
        );
      },
      onError: (Object error) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: error.toString(),
          ),
        );
      },
    );
  }

  final NotificationRepository _repository;

  StreamSubscription? _subscription;

  Future<void> markAsRead(String notificationId) async {
    try {
      emit(state.copyWith(isUpdating: true, clearError: true));

      await _repository.markAsRead(notificationId);

      emit(state.copyWith(isUpdating: false));
    } catch (error) {
      emit(
        state.copyWith(
          isUpdating: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> markAllAsRead() async {
    try {
      emit(state.copyWith(isUpdating: true, clearError: true));

      await _repository.markAllAsRead();

      emit(state.copyWith(isUpdating: false));
    } catch (error) {
      emit(
        state.copyWith(
          isUpdating: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      emit(state.copyWith(isUpdating: true, clearError: true));

      await _repository.deleteNotification(notificationId);

      emit(state.copyWith(isUpdating: false));
    } catch (error) {
      emit(
        state.copyWith(
          isUpdating: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
