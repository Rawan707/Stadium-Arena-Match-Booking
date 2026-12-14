const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats a [DateTime] into a readable label such as `Dec 9, 2026 • 7:30 PM`.
// String formatShowDate(DateTime date) {
//   final month = _monthNames[date.month - 1];
//   final hour24 = date.hour;
//   final period = hour24 >= 12 ? 'PM' : 'AM';
//   final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
//   final minute = date.minute.toString().padLeft(2, '0');
//   return '$month ${date.day}, ${date.year} • $hour12:$minute $period';
// }

/// Formats a [DateTime] into a readable date such as `Dec 9, 2026`.
String formatShowDate(DateTime date) {
  final month = _monthNames[date.month - 1];
  return '$month ${date.day}, ${date.year}';
}
