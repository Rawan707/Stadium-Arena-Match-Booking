import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stadium_shared/stadium_shared.dart';

import 'show_state.dart';

class ShowCubit extends Cubit<ShowState> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _showsSubscription;
  List<ShowModel> _allShows = const [];
  String _searchQuery = '';

  ShowCubit() : super(const ShowInitial()) {
    fetchShows();
  }

  /// Subscribes to active shows ordered by creation time (newest first).
  void fetchShows() {
    _showsSubscription?.cancel();
    emit(const ShowLoading());

    try {
      _showsSubscription = FirebaseFirestore.instance
          .collection('shows')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen(
        (snapshot) {
          try {
            _allShows = snapshot.docs
                .map((doc) => ShowModel.fromMap(doc.id, doc.data()))
                .toList();

            emit(
              ShowLoaded(
                allShows: _allShows,
                filteredShows: _filterShows(_allShows, _searchQuery),
                searchQuery: _searchQuery,
              ),
            );
          } catch (e) {
            emit(ShowError('Failed to parse shows: $e'));
          }
        },
        onError: (error) {
          emit(ShowError(error.toString()));
        },
      );
    } catch (e) {
      emit(ShowError(e.toString()));
    }
  }

  /// Filters loaded shows by [query] (case-insensitive partial title match).
  void searchShows(String query) {
    _searchQuery = query;
    if (state is ShowLoaded) {
      emit(
        ShowLoaded(
          allShows: _allShows,
          filteredShows: _filterShows(_allShows, _searchQuery),
          searchQuery: _searchQuery,
        ),
      );
    }
  }

  List<ShowModel> _filterShows(List<ShowModel> shows, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return List<ShowModel>.unmodifiable(shows);
    }
    return shows
        .where((show) => show.title.toLowerCase().contains(normalized))
        .toList();
  }

  @override
  Future<void> close() {
    _showsSubscription?.cancel();
    return super.close();
  }
}
