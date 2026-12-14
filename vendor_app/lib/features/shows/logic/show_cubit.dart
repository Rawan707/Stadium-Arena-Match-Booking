
import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stadium_shared/stadium_shared.dart';

import '../data/show_repository.dart';

class ShowState {
  const ShowState({
    this.shows = const [],
    this.dashboardStats,
    this.isLoading = false,
    this.isSaving = false,
    this.isDeleting = false,
    this.isDashboardLoading = false,
    this.dashboardError,
    this.errorMessage,
    this.successMessage,
  });

  final List<ShowModel> shows;
  final DashboardStats? dashboardStats;
  final bool isLoading;
  final bool isSaving;
  final bool isDeleting;
  final bool isDashboardLoading;
  final String? dashboardError;
  final String? errorMessage;
  final String? successMessage;

  ShowState copyWith({
    List<ShowModel>? shows,
    DashboardStats? dashboardStats,
    bool? isLoading,
    bool? isSaving,
    bool? isDeleting,
    bool? isDashboardLoading,
    String? dashboardError,
    String? errorMessage,
    String? successMessage,
    bool clearDashboardError = false,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ShowState(
      shows: shows ?? this.shows,
      dashboardStats: dashboardStats ?? this.dashboardStats,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isDeleting: isDeleting ?? this.isDeleting,
      isDashboardLoading:
          isDashboardLoading ?? this.isDashboardLoading,
      dashboardError: clearDashboardError
          ? null
          : dashboardError ?? this.dashboardError,
      errorMessage:
          clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
    );
  }
}

class ShowCubit extends Cubit<ShowState> {
  ShowCubit(this._repository) : super(const ShowState());

  final ShowRepository _repository;

  StreamSubscription<List<ShowModel>>? _subscription;
  StreamSubscription<DashboardStats>? _dashboardSubscription;

  // Load active shows from Firestore.
  void loadShows() {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    ));

    _subscription?.cancel();

    _subscription = _repository.watchActiveShows().listen(
      (shows) {
        emit(state.copyWith(
          shows: shows,
          isLoading: false,
          clearError: true,
        ));
      },
      onError: (error) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load shows: $error',
        ));
      },
    );
  }

  // Watch dashboard statistics in real time.
  void loadDashboardStats() {
    if (_dashboardSubscription != null) return;

    emit(state.copyWith(
      isDashboardLoading: true,
      clearDashboardError: true,
    ));

    _dashboardSubscription = _repository.watchDashboardStats().listen(
      (stats) {
        emit(state.copyWith(
          dashboardStats: stats,
          isDashboardLoading: false,
          clearDashboardError: true,
        ));
      },
      onError: (error) {
        emit(state.copyWith(
          isDashboardLoading: false,
          dashboardError: 'Failed to load dashboard statistics: $error',
        ));
      },
    );
  }

  // Create a new show.
  Future<bool> createShow({
    required String title,
    required String description,
    required DateTime showDate,
    File? imageFile,
    String? imageUrl,
    required List<TimeSlotModel> timeSlots,
  }) async {
    if (state.isSaving) return false;

    emit(state.copyWith(
      isSaving: true,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await _repository.createShow(
        title: title,
        description: description,
        showDate: showDate,
        imageUrl: imageUrl ?? '',
        localImagePath: imageFile?.path,
        timeSlots: timeSlots,
      );

      emit(state.copyWith(
        isSaving: false,
        successMessage: 'Show created successfully!',
        clearError: true,
      ));

      return true;
    } catch (error) {
      emit(state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to create show: $error',
        clearSuccess: true,
      ));

      return false;
    }
  }

  // Update an existing show.
  Future<bool> updateShow({
    required String showId,
    required String title,
    required String description,
    required DateTime showDate,
    File? imageFile,
    String? imageUrl,
    String? localImagePath,
    required List<TimeSlotModel> timeSlots,
  }) async {
    if (state.isSaving) return false;

    emit(state.copyWith(
      isSaving: true,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await _repository.updateShow(
        showId: showId,
        title: title,
        description: description,
        showDate: showDate,
        imageUrl: imageUrl ?? '',
        localImagePath: imageFile?.path ?? localImagePath,
        timeSlots: timeSlots,
      );

      emit(state.copyWith(
        isSaving: false,
        successMessage: 'Show updated successfully!',
        clearError: true,
      ));

      return true;
    } catch (error) {
      emit(state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to update show: $error',
        clearSuccess: true,
      ));

      return false;
    }
  }

  // Delete a show.
  Future<bool> deleteShow(String showId) async {
    if (state.isDeleting) return false;

    emit(state.copyWith(
      isDeleting: true,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await _repository.deleteShow(showId);

      emit(state.copyWith(
        isDeleting: false,
        successMessage: 'Show deleted successfully!',
        clearError: true,
      ));

      return true;
    } catch (error) {
      emit(state.copyWith(
        isDeleting: false,
        errorMessage: 'Failed to delete show: $error',
        clearSuccess: true,
      ));

      return false;
    }
  }

  // Get all time slots for a show.
  Future<List<TimeSlotModel>> getTimeSlots(String showId) {
    return _repository.getTimeSlots(showId);
  }

  // Get time slots count for a show.
  Future<int> getTimeSlotsCount(String showId) {
    return _repository.getTimeSlotsCount(showId);
  }

  // Watch booked seats in real time.
  Stream<Set<int>> watchBookedSeats(
    String showId,
    String slotId,
  ) {
    return _repository.watchBookedSeats(showId, slotId);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await _dashboardSubscription?.cancel();
    await super.close();
  }
}
