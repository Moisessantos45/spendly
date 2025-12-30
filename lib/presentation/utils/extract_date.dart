DateTime? extractDate(String text) {
  // Patrones comunes de fecha en tickets
  final datePatterns = [
    // yyyy-mm-dd o yyyy/mm/dd (formato ISO)
    RegExp(r'(\d{4})[-/:]\s*(\d{1,2})[-/:]\s*(\d{1,2})'),
    // dd/mm/yyyy completo
    RegExp(r'(\d{1,2})[-/:]\s*(\d{1,2})[-/:]\s*(\d{4})'),
    // Patrones con años de 2 dígitos - intentamos ambos formatos
    RegExp(r'(\d{1,2})[-/:]\s*(\d{1,2})[-/:]\s*(\d{2})'),
    // dd de mes de yyyy (español)
    RegExp(r'(\d{1,2})\s+de\s+(\w+)\s+de\s+(\d{4})'),
  ];

  for (var pattern in datePatterns) {
    final match = pattern.firstMatch(text);
    if (match != null) {
      try {
        DateTime? result;

        if (pattern == datePatterns[0]) {
          // yyyy-mm-dd
          int year = int.parse(match.group(1)!);
          int month = int.parse(match.group(2)!);
          int day = int.parse(match.group(3)!);
          result = _tryCreateDate(year, month, day);
        } else if (pattern == datePatterns[1]) {
          // dd/mm/yyyy - formato europeo/latinoamericano
          int day = int.parse(match.group(1)!);
          int month = int.parse(match.group(2)!);
          int year = int.parse(match.group(3)!);
          result = _tryCreateDate(year, month, day);
        } else if (pattern == datePatterns[2]) {
          // Años de 2 dígitos - intentamos ambos formatos
          int first = int.parse(match.group(1)!);
          int second = int.parse(match.group(2)!);
          int yearShort = int.parse(match.group(3)!);

          // Convertir año de 2 dígitos a 4 dígitos
          int year = yearShort < 50 ? 2000 + yearShort : 1900 + yearShort;

          // Intentar primero como dd/mm/yy (formato europeo)
          result = _tryCreateDate(year, second, first);

          // Si falla, intentar como mm/dd/yy (formato americano)
          result ??= _tryCreateDate(year, first, second);
        } else {
          // texto como "15 de enero de 2024"
          int day = int.parse(match.group(1)!);
          int month = _monthNameToNumber(match.group(2)!);
          int year = int.parse(match.group(3)!);
          result = _tryCreateDate(year, month, day);
        }

        if (result != null) {
          return result;
        }
      } catch (e) {
        continue;
      }
    }
  }
  return null;
}

DateTime? _tryCreateDate(int year, int month, int day) {
  try {
    // Validar rangos básicos
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;
    if (year < 1900 || year > 2100) return null;

    return DateTime(year, month, day);
  } catch (e) {
    return null;
  }
}

int _monthNameToNumber(String monthName) {
  final months = {
    'ene': 1,
    'enero': 1,
    'jan': 1,
    'january': 1,
    'feb': 2,
    'febrero': 2,
    'february': 2,
    'mar': 3,
    'marzo': 3,
    'march': 3,
    'abr': 4,
    'abril': 4,
    'apr': 4,
    'april': 4,
    'may': 5,
    'mayo': 5,
    'jun': 6,
    'junio': 6,
    'june': 6,
    'jul': 7,
    'julio': 7,
    'july': 7,
    'ago': 8,
    'agosto': 8,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'septiembre': 9,
    'september': 9,
    'oct': 10,
    'octubre': 10,
    'october': 10,
    'nov': 11,
    'noviembre': 11,
    'november': 11,
    'dic': 12,
    'diciembre': 12,
    'dec': 12,
    'december': 12,
  };

  String key = monthName.toLowerCase();
  return months[key] ?? months[key.substring(0, 3.clamp(0, key.length))] ?? 1;
}
