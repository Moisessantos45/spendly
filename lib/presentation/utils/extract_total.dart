import 'dart:math' as Math;

double? extractTotal(String text) {
  // Normalizar el texto (quita acentos, ajusta espacios) y crear una versión
  // compacta (sin espacios) para las búsquedas por regex.
  String normalizedText = _normalizeForSearch(text)
      .replaceAll(
        's',
        '\$',
      ) // Reemplazar 's' por '$' (mantener comportamiento previo)
      .replaceAll(
        ' ',
        '',
      ) // Eliminar espacios para facilitar búsqueda con regex
      .replaceAll(',', '.'); // Convertir comas a puntos decimales

  // Filtrar fechas en formato MM/DD/YY, DD/MM/YY para evitar confusión con números monetarios
  normalizedText = _removeDatePatterns(normalizedText);

  // Lista de patrones más comprehensiva
  final totalPatterns = [
    // Patrones con "total" seguido de posibles caracteres y luego el número
    RegExp(r'total[^\d]*\$?(\d+\.?\d*)'),
    RegExp(r'total[^:]*:[\s\S]*?(\d+\.?\d*)'),

    // Patrones que buscan después de "total" con diferentes separadores
    RegExp(r'total[^\d]*[:\-*]*[\s\S]*?(\d+\.?\d{2})'),

    // Patrones para casos como "Total M.#.:$114.50"
    RegExp(r'total[^.]*\.*[^.]*:[\s\S]*?(\d+\.?\d{2})'),

    // Buscar números con símbolo de moneda en cualquier contexto
    RegExp(r'\$(\d+\.?\d{2})\b'),

    // Buscar los números más grandes con dos decimales (asumiendo que es el total)
    RegExp(r'(\d+\.\d{2})\b'),
  ];

  // También buscar en líneas individuales
  final lines = text.split('\n');
  List<double> possibleTotals = [];

  // Buscar en cada línea por separado
  for (int i = 0; i < lines.length; i++) {
    String originalLine = lines[i];
    // Versión normalizada pero conservando espacios para detectar frases como "total a pagar"
    String lineForContains = _normalizeForSearch(originalLine);
    // Versión compacta para aplicar regex similares a las del texto completo
    String lineNormalized = lineForContains
        .replaceAll('s', '\$')
        .replaceAll(' ', '')
        .replaceAll(',', '.');

    // Verificar si la línea contiene "total" o frases relacionadas (ej: "total a pagar")
    if (lineForContains.contains('total') ||
        lineForContains.contains('total a pagar') ||
        lineNormalized.contains('totalapagar')) {
      // CASO 1: Buscar en la misma línea (patrones tradicionales)
      for (var pattern in totalPatterns) {
        final match = pattern.firstMatch(lineNormalized);
        if (match != null && match.group(1) != null) {
          try {
            final value = double.parse(match.group(1)!);
            possibleTotals.add(value);
            print('Encontrado en misma línea: "${lines[i]}" -> $value');
          } catch (e) {
            continue;
          }
        }
      }

      // CASO 2: Buscar en la línea siguiente
      if (i + 1 < lines.length) {
        String nextLine = lines[i + 1].trim();
        double? nextLineValue = _extractNumberFromLine(nextLine);
        if (nextLineValue != null) {
          possibleTotals.add(nextLineValue);
          print('Encontrado en línea siguiente: "$nextLine" -> $nextLineValue');
        }
      }

      // CASO 3: Buscar en la línea ANTERIOR (nuevo caso)
      if (i > 0) {
        String prevLine = lines[i - 1].trim();
        double? prevLineValue = _extractNumberFromLine(prevLine);
        if (prevLineValue != null) {
          possibleTotals.add(prevLineValue);
          print('Encontrado en línea anterior: "$prevLine" -> $prevLineValue');
        }
      }
    }
  }

  // Si no encontramos en líneas con "total", buscar en todo el texto
  if (possibleTotals.isEmpty) {
    for (var pattern in totalPatterns) {
      final matches = pattern.allMatches(normalizedText);
      for (var match in matches) {
        if (match.group(1) != null) {
          try {
            final value = double.parse(match.group(1)!);
            possibleTotals.add(value);
            print('Encontrado en texto normalizado: $value');
          } catch (e) {
            continue;
          }
        }
      }
    }
  }

  // Filtrar valores razonables (evitar números muy pequeños)
  possibleTotals = possibleTotals.where((value) => value > 1.0).toList();

  if (possibleTotals.isNotEmpty) {
    // Ordenar de mayor a menor y tomar el más grande
    possibleTotals.sort((a, b) => b.compareTo(a));
    print('Total seleccionado: ${possibleTotals.first}');
    return possibleTotals.first;
  }

  print('No se encontró ningún total válido');
  return null;
}

// Función auxiliar para extraer números de una línea
double? _extractNumberFromLine(String line) {
  // Filtrar fechas primero
  String lineWithoutDates = _removeDatePatterns(line);
  
  // Normalizar separadores decimales
  String normalized = lineWithoutDates
      .replaceAll(',', '.')
      .replaceAll(':', '.');
  
  // Patrones monetarios en orden de prioridad
  final monetaryPatterns = [
    RegExp(r'\$\s*(\d+\.\d{2})\b'),           // $123.45
    RegExp(r'\b(\d+\.\d{2})\s*\$'),           // 123.45$  
    RegExp(r'\b(\d{1,6}\.\d{2})\b'),          // 123.45 (limitar a 6 dígitos para evitar números de referencia)
    RegExp(r'\$\s*(\d+)\.?(\d{0,2})\b'),      // $123 o $123.4
  ];
  
  for (var pattern in monetaryPatterns) {
    final match = pattern.firstMatch(normalized);
    if (match != null) {
      String numberStr = match.group(1) ?? '';
      if (pattern == monetaryPatterns[3]) { // Caso especial del último patrón
        String decimal = match.group(2) ?? '';
        numberStr = '$numberStr.${decimal.padRight(2, '0')}';
      }
      
      if (numberStr.isNotEmpty) {
        try {
          double value = double.parse(numberStr);
          if (value > 1.0 && value < 50000.0) { // Rango razonable para totales
            return value;
          }
        } catch (_) {}
      }
    }
  }
  
  // También permitir línea que solo sea número
  final simplePattern = RegExp(r'^\$?\s*(\d+\.?\d*)\s*$');
  final match = simplePattern.firstMatch(normalized);
  if (match != null && match.group(1) != null) {
    try {
      double value = double.parse(match.group(1)!);
      if (value > 1.0 && value < 50000.0) {
        return value;
      }
    } catch (_) {}
  }

  return null;
}

// Función adicional para buscar específicamente el patrón: número + Total + número
double? extractTotalFromNumberTotalNumberPattern(List<String> lines) {
  for (int i = 1; i < lines.length - 1; i++) {
    String currentLine = lines[i].toLowerCase().trim();

    // Verificar si la línea actual es "total"
    if (currentLine == 'total' || currentLine.contains('total')) {
      String prevLine = lines[i - 1].trim();
      String nextLine = lines[i + 1].trim();

      print('Analizando patrón: "$prevLine" -> "$currentLine" -> "$nextLine"');

      // Extraer números de líneas anterior y siguiente
      double? prevNumber = _extractNumberFromLine(prevLine);
      double? nextNumber = _extractNumberFromLine(nextLine);

      // Si ambas líneas tienen números, tomar el más grande
      if (prevNumber != null && nextNumber != null) {
        double selected = prevNumber > nextNumber ? prevNumber : nextNumber;
        print(
          'Ambas líneas tienen números: $prevNumber y $nextNumber -> seleccionado: $selected',
        );
        return selected;
      }
      // Si solo la línea anterior tiene número
      else if (prevNumber != null) {
        print('Solo línea anterior tiene número: $prevNumber');
        return prevNumber;
      }
      // Si solo la línea siguiente tiene número
      else if (nextNumber != null) {
        print('Solo línea siguiente tiene número: $nextNumber');
        return nextNumber;
      }
    }
  }
  return null;
}

// Función principal mejorada que usa todos los enfoques
double? extractTotalEnhanced(String text) {
  final lines = text.split('\n');
  print('=== INICIANDO EXTRACCIÓN DE TOTAL MEJORADA ===');

  // 1. NUEVO: Búsqueda específica para patrones de Walmart
  double? walmartResult = _extractWalmartTotal(lines, text);
  if (walmartResult != null) {
    print('✅ Total encontrado con patrón Walmart: $walmartResult');
    return walmartResult;
  }

  // 2. Intentar con el patrón específico: número + Total + número
  double? patternResult = extractTotalFromNumberTotalNumberPattern(lines);
  if (patternResult != null) {
    print('✅ Total encontrado con patrón número+Total+número: $patternResult');
    return patternResult;
  }

  // 3. Intentar con el método principal original
  double? mainResult = extractTotal(text);
  if (mainResult != null) {
    print('✅ Total encontrado con método principal: $mainResult');
    return mainResult;
  }

  // 4. Fallback con importe y otros términos
  double? importeResult = _extractByKeywords(lines, text);
  if (importeResult != null) {
    print('✅ Total encontrado por palabras clave: $importeResult');
    return importeResult;
  }

  // 5. Último recurso: número más grande
  double? largestNumber = findLargestNumberWithTwoDecimals(text);
  if (largestNumber != null) {
    print('⚠️ Total estimado (número más grande): $largestNumber');
    return largestNumber;
  }

  print('❌ No se pudo encontrar el total');
  return null;
}

// NUEVA FUNCIÓN: Manejo específico para recibos de Walmart
double? _extractWalmartTotal(List<String> lines, String fullText) {
  print('Analizando patrón Walmart...');
  
  // Buscar línea que contenga solo "TOTAL" o "TOTAL" con espacios
  for (int i = 0; i < lines.length; i++) {
    String currentLine = lines[i].trim();
    String normalizedLine = _normalizeForSearch(currentLine);
    
    // Verificar si es una línea que contiene principalmente "TOTAL"
    if (normalizedLine == 'total' || 
        (normalizedLine.contains('total') && currentLine.trim().length <= 10)) {
      
      print('Encontrada línea TOTAL en posición $i: "$currentLine"');
      
      // Buscar en las siguientes 3-5 líneas por un número válido
      for (int j = i + 1; j < Math.min(i + 6, lines.length); j++) {
        String candidateLine = lines[j].trim();
        
        // Saltar líneas que claramente no son totales
        if (_isNonTotalLine(candidateLine)) {
          continue;
        }
        
        double? candidate = _extractNumberFromLine(candidateLine);
        if (candidate != null && candidate > 10.0) { // Mínimo razonable para total
          print('Candidato encontrado en línea $j: "$candidateLine" -> $candidate');
          
          // Validar que sea realmente el total comparando con otros números
          if (_isValidTotal(candidate, fullText, i)) {
            return candidate;
          }
        }
      }
      
      // También buscar en línea anterior por si acaso
      if (i > 0) {
        double? prevCandidate = _extractNumberFromLine(lines[i - 1]);
        if (prevCandidate != null && prevCandidate > 10.0 && 
            _isValidTotal(prevCandidate, fullText, i)) {
          print('Total encontrado en línea anterior: ${lines[i - 1]} -> $prevCandidate');
          return prevCandidate;
        }
      }
    }
  }
  
  return null;
}

// Función para identificar líneas que claramente NO son totales
bool _isNonTotalLine(String line) {
  String normalized = _normalizeForSearch(line);
  
  // Lista de palabras/frases que indican que NO es una línea de total
  final nonTotalIndicators = [
    'redondeo',
    'efectivo', 
    'cambio',
    'bancomer',
    'compra',
    'disposicion',
    'comision',
    'autorizacion',
    'afiliacion',
    'beneficios',
    'disponibles',
    'nombre cliente',
    'cliente',
    'tarjeta',
    'cuenta',
    'referencia'
  ];
  
  return nonTotalIndicators.any((indicator) => normalized.contains(indicator));
}

// Función para validar que un candidato sea realmente el total
bool _isValidTotal(double candidate, String fullText, int totalLineIndex) {
  // Extraer todos los números con decimales del texto
  List<double> allNumbers = [];
  final matches = RegExp(r'(\d+\.\d{2})').allMatches(fullText);
  
  for (var match in matches) {
    try {
      double num = double.parse(match.group(1)!);
      if (num > 1.0) allNumbers.add(num);
    } catch (e) {
      continue;
    }
  }
  
  if (allNumbers.isEmpty) return true;
  
  allNumbers.sort((a, b) => b.compareTo(a));
  
  // El total debe estar entre los 3 números más grandes, pero no ser ridículamente grande
  int candidateRank = allNumbers.indexOf(candidate);
  
  // Si el candidato está en el top 3 de números más grandes, es probable que sea el total
  if (candidateRank >= 0 && candidateRank <= 2) {
    print('Candidato $candidate está en posición ${candidateRank + 1} de números más grandes');
    return true;
  }
  
  // También considerar válido si es al menos el 60% del número más grande
  double maxNumber = allNumbers.first;
  if (candidate >= maxNumber * 0.6) {
    print('Candidato $candidate es al menos 60% del más grande ($maxNumber)');
    return true;
  }
  
  return false;
}

// Función mejorada para extraer por palabras clave
double? _extractByKeywords(List<String> lines, String fullText) {
  final keywords = ['importe', 'venta total', 'venta', 'monto total', 'total a pagar'];
  
  for (String keyword in keywords) {
    // Buscar en líneas individuales
    for (int i = 0; i < lines.length; i++) {
      String lineNormalized = _normalizeForSearch(lines[i]);
      
      if (lineNormalized.contains(keyword)) {
        print('Encontrada palabra clave "$keyword" en línea $i: "${lines[i]}"');
        
        // Caso especial: Si la línea contiene "IMPORTE:" seguido de número
        if (keyword == 'importe' && lineNormalized.contains('importe:')) {
          // Buscar número después de los dos puntos
          RegExp pattern = RegExp(r'importe:\s*(\d+\.?\d*)');
          final match = pattern.firstMatch(lineNormalized.replaceAll(',', '.'));
          if (match != null && match.group(1) != null) {
            try {
              double value = double.parse(match.group(1)!);
              print('Valor después de IMPORTE: encontrado: $value');
              
              // Validar que no sea un número de referencia muy grande
              if (value > 10.0 && value < 10000.0) {
                return value;
              }
            } catch (e) {
              continue;
            }
          }
        }
        
        // Buscar en misma línea, línea anterior y siguiente
        List<String> searchLines = [];
        if (i > 0) searchLines.add(lines[i - 1]);
        searchLines.add(lines[i]);
        if (i < lines.length - 1) searchLines.add(lines[i + 1]);
        
        for (String searchLine in searchLines) {
          double? candidate = _extractNumberFromLine(searchLine);
          if (candidate != null && candidate > 10.0) {
            if (_isValidTotal(candidate, fullText, i)) {
              return candidate;
            }
          }
        }
      }
    }
  }
  
  return null;
}

// Función para encontrar el número más grande con dos decimales
double? findLargestNumberWithTwoDecimals(String text) {
  // Primero filtrar fechas del texto para evitar confusión
  String textWithoutDates = _removeDatePatterns(text);

  final matches = RegExp(r'(\d+\.\d{2})').allMatches(textWithoutDates);
  List<double> numbers = [];

  for (var match in matches) {
    try {
      numbers.add(double.parse(match.group(1)!));
    } catch (e) {
      continue;
    }
  }

  if (numbers.isNotEmpty) {
    numbers.sort((a, b) => b.compareTo(a));
    return numbers.first;
  }

  return null;
}

// Función para remover patrones de fechas que pueden confundirse con números monetarios
String _removeDatePatterns(String text) {
  // Patrones de fechas comunes que pueden confundirse con números monetarios
  final datePatterns = [
    RegExp(r'\b\d{2}/\d{2}/\d{2}\b'), // MM/DD/YY o DD/MM/YY (como 08/28/25)
    RegExp(r'\b\d{2}/\d{2}/\d{4}\b'), // MM/DD/YYYY o DD/MM/YYYY
    RegExp(r'\b\d{1,2}/\d{1,2}/\d{2,4}\b'), // M/D/YY o MM/DD/YYYY (flexible)
    RegExp(r'\b\d{2}-\d{2}-\d{2}\b'), // MM-DD-YY formato con guiones
    RegExp(r'\b\d{2}-\d{2}-\d{4}\b'), // MM-DD-YYYY formato con guiones
  ];

  String cleanedText = text;

  for (var pattern in datePatterns) {
    cleanedText = cleanedText.replaceAll(pattern, ' [FECHA_REMOVIDA] ');
  }

  return cleanedText;
}

// Normaliza texto para búsqueda: minúsculas, elimina acentos y normaliza espacios
String _normalizeForSearch(String text) {
  // Convertir a minúsculas
  String s = text.toLowerCase();

  // Reemplazar acentos comunes
  final Map<String, String> accents = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
  };

  accents.forEach((k, v) {
    s = s.replaceAll(k, v);
  });

  // Normalizar espacios múltiples a uno y recortar
  s = s.replaceAll(RegExp(r"\s+"), ' ').trim();

  return s;
}