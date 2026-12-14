import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stadium_shared/stadium_shared.dart';
import './time_slot_state.dart';
import '../../services/show_service.dart';

class TimeSlotCubit extends Cubit<TimeSlotState> {
  final String showId;   // lazem yeb2a m3aya mn elly ably 3shan afetch el slots bta3to howa
  final ShowService _service = ShowService();
  StreamSubscription<List<TimeSlotModel>>? _slotsSubscription;

  TimeSlotCubit({required this.showId})
      : super(const TimeSlotState(isLoading: true)) {
    fetchTimeSlots();   // bttnafez telka2y
  }

  void fetchTimeSlots() {
    emit(state.copyWith(isLoading: true));
    _slotsSubscription?.cancel();
    _slotsSubscription = _service.watchActiveSlots(showId).listen(
      (slots) {
        emit(state.copyWith(isLoading: false, slots: slots));
      },
      onError: (error) {
        emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
      },
    );
  }

  @override
  Future<void> close() {
    _slotsSubscription?.cancel();
    return super.close();
  }

/*
  void fetchTimeSlots() {
    emit(state.copyWith(isLoading: true));
    try {
      _slotsSubscription = FirebaseFirestore.instance
          .collection('shows')
          .doc(showId)
          .collection('timeSlots')
          .snapshots()   // returns a stream of snapshots, bnsma3 ay updates bt7sal 3la el collection
          .listen(
        (snapshot) {
          final slots = snapshot.docs
              .map((d) => TimeSlotModel.fromMap(d.id, d.data()))
              .where((s) => s.isActive)
              .toList();
          emit(state.copyWith(isLoading: false, slots: slots));
        },
        onError: (error) {
          emit(state.copyWith(
              isLoading: false, errorMessage: error.toString()));
        },
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _slotsSubscription?.cancel();
    return super.close();
  }
  */
}