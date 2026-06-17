/// Small, dependency-free date helpers. The app does not use `intl`, so the
/// Spanish month abbreviations live here and are shared across features (the
/// equivalents in `child_profile.dart` are private to that model).
library;

const List<String> _monthAbbr = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// "10 jun 2026"
String formatShortDate(DateTime date) {
  final local = date.toLocal();
  return '${local.day} ${_monthAbbr[local.month - 1]} ${local.year}';
}

/// "10 jun 2026 · 14:30"
String formatShortDateTime(DateTime date) {
  final local = date.toLocal();
  final h = local.hour.toString().padLeft(2, '0');
  final m = local.minute.toString().padLeft(2, '0');
  return '${formatShortDate(local)} · $h:$m';
}

/// "14:30" — used for individual chat message timestamps.
String formatTime(DateTime date) {
  final local = date.toLocal();
  final h = local.hour.toString().padLeft(2, '0');
  final m = local.minute.toString().padLeft(2, '0');
  return '$h:$m';
}
