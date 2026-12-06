import 'package:material_ui/material_ui.dart';

enum SeatStatus { available, booked, selected }

class SeatWidget extends StatelessWidget {
  final int number;
  final SeatStatus status;
  final VoidCallback? onTap;

  const SeatWidget({
    super.key,
    required this.number,
    required this.status,
    this.onTap,
  });

  Color get _color {
    switch (status) {
      case SeatStatus.booked:
        return Colors.grey.shade400;
      case SeatStatus.selected:
        return Colors.green;
      case SeatStatus.available:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // null onTap = booked seat can't be pressed
      onTap: status == SeatStatus.booked ? null : onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black54),
        ),
        alignment: Alignment.center,
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: status == SeatStatus.selected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}