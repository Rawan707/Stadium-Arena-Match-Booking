import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import 'seat_widget.dart';

class SeatLayout extends StatelessWidget {
  final Set<int> bookedSeats;
  final Set<int> selectedSeats;
  final void Function(int seatNumber)? onSeatTap; // null = read-only (vendor)

  const SeatLayout({
    super.key,
    required this.bookedSeats,
    this.selectedSeats = const {},
    this.onSeatTap,
  });

  static const int _columns = 11;
  static const double _spacing = 8;

  // Rows 1-4: left block (cols 0-3) + right block (cols 6-10). Row 5: all 11.
  static bool _hasSeat(int row, int col) {
    if (row == 4) return true;
    return col <= 3 || col >= 6;
  }

  SeatStatus _statusOf(int seat) {
    if (bookedSeats.contains(seat)) return SeatStatus.booked;
    if (selectedSeats.contains(seat)) return SeatStatus.selected;
    return SeatStatus.available;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final seatSize =
            (constraints.maxWidth - 24 - _spacing * (_columns - 1)) / _columns;

        int seatNumber = 0; // increases row by row: 1..47
        final rows = <Widget>[];

        for (int row = 0; row < 5; row++) {
          final cells = <Widget>[];
          for (int col = 0; col < _columns; col++) {
            if (_hasSeat(row, col)) {
              seatNumber++;
              final n = seatNumber;
              cells.add(SizedBox(
                width: seatSize,
                height: seatSize,
                child: SeatWidget(
                  number: n,
                  status: _statusOf(n),
                  onTap: onSeatTap == null ? null : () => onSeatTap!(n),
                ),
              ));
            } else {
              cells.add(SizedBox(width: seatSize, height: seatSize)); // gap
            }
            if (col < _columns - 1) cells.add(const SizedBox(width: _spacing));
          }
          rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: cells));
          if (row < 4) rows.add(const SizedBox(height: _spacing));
        }
        assert(seatNumber == AppConstants.totalSeats);

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: rows),
          ),
        );
      },
    );
  }
}