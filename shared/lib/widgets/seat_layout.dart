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
    if (row == 4) return true;   // last row has all seats
    return col <= 3 || col >= 6;  // col 4 and col 5 are gaps so they are not inculded
  }

  SeatStatus _statusOf(int seat) {
    if (bookedSeats.contains(seat)) return SeatStatus.booked;
    if (selectedSeats.contains(seat)) return SeatStatus.selected;
    return SeatStatus.available;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(     // Use LayoutBuilder 3shan ne3raf el width wa height bta3 el parent widget wa ne7seb el seat size based 3aleha + 3shan el layout yeb2a responsive 3la ay screen.
      builder: (context, constraints) {
        final seatSize =
            (constraints.maxWidth - 24 - _spacing * (_columns - 1)) / _columns;

        int seatNumber = 0; // increases row by row: 1..47, wa dah el number elly hayet3rd 3la el screen.
        final rows = <Widget>[];   // for all rows

        for (int row = 0; row < 5; row++) {
          final cells = <Widget>[];   // for each row, han3mel list of cells (seats & gaps).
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
              cells.add(SizedBox(width: seatSize, height: seatSize)); // box bardo bs fady mn gher child
            }
            if (col < _columns - 1) cells.add(const SizedBox(width: _spacing));
          }
          rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: cells));  // add the row to the list of rows
          if (row < 4) rows.add(const SizedBox(height: _spacing));   // add spacing between rows
        }
        assert(seatNumber == AppConstants.totalSeats);  // lazem yeb2o ad ba3d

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