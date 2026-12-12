import 'package:material_ui/material_ui.dart';

const _months = [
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

String formatMonth(DateTime date) {
  return '${_months[date.month - 1].toUpperCase()} ${date.year}';
}

String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  return '$day ${_months[date.month - 1]} ${date.year}';
}

String formatRateTime(BuildContext context, DateTime date) {
  return MaterialLocalizations.of(context)
      .formatTimeOfDay(TimeOfDay.fromDateTime(date));
}

String formatRateUpdate(BuildContext context, DateTime date) {
  final today = DateUtils.isSameDay(date, DateTime.now());
  final day = today
      ? 'today'
      : MaterialLocalizations.of(context).formatMediumDate(date);
  return '$day, ${formatRateTime(context, date)}';
}
