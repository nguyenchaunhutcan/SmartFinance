const maxSafeVnd = 9007199254740991;

int validateVndAmount(double value, {String fieldName = 'amount'}) {
  if (!value.isFinite ||
      value < 0 ||
      value != value.truncateToDouble() ||
      value > maxSafeVnd) {
    throw ArgumentError.value(
      value,
      fieldName,
      'must be a non-negative whole VND value within the safe integer range',
    );
  }
  return value.toInt();
}

double vndNumericToDouble(Object value) {
  final parsed = switch (value) {
    num number => number.toDouble(),
    String text => double.parse(text),
    _ => throw ArgumentError.value(value, 'value', 'must be numeric'),
  };
  return validateVndAmount(parsed).toDouble();
}
