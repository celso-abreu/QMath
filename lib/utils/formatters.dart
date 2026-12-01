String formatAnswer(num value, {bool forceDecimal = false}) {
  final number = value.toDouble();
  if (!forceDecimal && number == number.roundToDouble()) {
    return number.toInt().toString();
  }
  return number.toStringAsFixed(1).replaceAll('.', ',');
}

num? parseAnswerInput(String input) {
  final normalized = input.trim().replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  final value = num.tryParse(normalized);
  if (value == null || !value.isFinite) return null;
  return value;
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
