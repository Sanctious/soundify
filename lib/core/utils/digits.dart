/// Converts Persian and Arabic-Indic digits in [input] to ASCII digits.
String normalizeDigits(String input) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final out = StringBuffer();
  for (final ch in input.split('')) {
    final p = persian.indexOf(ch);
    final a = arabic.indexOf(ch);
    out.write(p >= 0 ? '$p' : (a >= 0 ? '$a' : ch));
  }
  return out.toString();
}

/// Converts ASCII digits in [input] to Persian digits for display.
String toPersianDigits(String input) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  return input.replaceAllMapped(
    RegExp(r'\d'),
    (m) => persian[int.parse(m[0]!)],
  );
}
