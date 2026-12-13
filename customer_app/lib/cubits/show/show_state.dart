import 'package:stadium_shared/stadium_shared.dart';

abstract class ShowState {
  const ShowState();
}

class ShowInitial extends ShowState {
  const ShowInitial();
}

class ShowLoading extends ShowState {
  const ShowLoading();
}

class ShowLoaded extends ShowState {
  final List<ShowModel> allShows;
  final List<ShowModel> filteredShows;
  final String searchQuery;

  const ShowLoaded({
    required this.allShows,
    required this.filteredShows,
    this.searchQuery = '',
  });
}

class ShowError extends ShowState {
  final String message;

  const ShowError(this.message);
}
