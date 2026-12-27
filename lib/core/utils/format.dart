// Formatting helpers shared across the site.
library;

String formatEuro(double value) {
  final fixed = value.toStringAsFixed(2);
  return '€$fixed';
}

String formatDateShort(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String formatDateTime(DateTime date) {
  final h = date.hour.toString().padLeft(2, '0');
  final m = date.minute.toString().padLeft(2, '0');
  return '${formatDateShort(date)} · $h:$m';
}

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String formatDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return key;
  final date = DateTime.tryParse(key);
  return date == null ? key : formatDateShort(date);
}
