import 'dart:async';     // to deal with streams and subscriptions
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import './seat_state.dart';

class SeatCubit extends Cubit<SeatState> {
  final String showId;
  final String slotId;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _seatSubscription;   // 3shan a listen le kol eh database updates

  SeatCubit({required this.showId, required this.slotId})
      : super(const SeatState(isLoading: true)) {    // initial state is loading true 3shan lma yeb2a first time open the screen yeb2a loading
    fetchBookedSeats();   // called without clicking or anything
  }

  void fetchBookedSeats() {
    emit(state.copyWith(isLoading: true));   // emit -> btb3at state gdeda
    try {
      _seatSubscription = FirebaseFirestore.instance
          .collection('shows')
          .doc(showId)
          .collection('timeSlots')
          .doc(slotId)  // bngeeb doc wahed bs wa howa elly el customer ekhtaro
          .snapshots()  // returns stream, bnsma3 ay updates bt7sal 3la el doc, ay update feh hy7sal rebuild le el UI
          .listen(   // 3shan n7aded hn3mel eh lma yeb2a feh ay update
        (doc) {
          final booked = List<int>.from(doc.data()?['bookedSeats'] ?? []).toSet();
          final selected = {...state.selectedSeats}..removeAll(booked);     // If someone else just booked a seat I selected, remove it from my selection
          emit(state.copyWith(   // ba3d ma gebna el data, nb3at state gdeda 3shan rebuild el UI
            isLoading: false,
            bookedSeats: booked,
            selectedSeats: selected,
          ));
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

  void toggleSeat(int seat) {    // ezay bykhtar wa ymsa7, toggle selected <--> available
    if (state.bookedSeats.contains(seat)) return;
    final selected = {...state.selectedSeats};   // copy of the current selected seats
    if (!selected.remove(seat)) selected.add(seat);
    emit(state.copyWith(selectedSeats: selected));  // bnb3at state gdeda 3shan rebuild el UI
  }

  @override
  Future<void> close() {
    _seatSubscription?.cancel();   // lama customer ye2fel el screen bn3mel unsubscribe
    return super.close();
  }
}