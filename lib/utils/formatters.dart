String formatAnswer(num value, {bool forceDecimal = false}) {
  final number = value.toDouble();
  if (!forceDecimal && number == number.roundToDouble()) {
    return number.toInt().toString();
  }
  return number.toStringAsFixed(1).replaceAll('.', ',');
}

String formatNumber(int value) => value.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (_) => '.',
);

String formatShortDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}
