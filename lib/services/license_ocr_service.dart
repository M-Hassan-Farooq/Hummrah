import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrResult {
  const OcrResult({
    this.extractedNumber,
    this.extractedExpiry,
    this.extractedName,
    this.rawText,
  });

  final String? extractedNumber;
  final String? extractedExpiry;
  final String? extractedName;

  /// Kept only in this in-memory scan result; never persist or log it.
  final String? rawText;

  bool get hasReadableFields =>
      extractedNumber != null || extractedExpiry != null || extractedName != null;
}

class OcrFieldMatch {
  const OcrFieldMatch({required this.matched, this.extractedValue});

  final bool matched;
  final String? extractedValue;
  bool get found => extractedValue != null && extractedValue!.isNotEmpty;
}

class OcrComparison {
  const OcrComparison({
    required this.licenseNumber,
    required this.expiryDate,
    required this.name,
  });

  final OcrFieldMatch licenseNumber;
  final OcrFieldMatch expiryDate;
  final OcrFieldMatch name;

  /// The OCR number and expiry both matched. Name is intentionally separate.
  bool get ocrMatch => licenseNumber.matched && expiryDate.matched;
  bool get nameMatch => name.matched;
  bool get allMatched => ocrMatch && nameMatch;
}

class LicenseOcrService {
  const LicenseOcrService._();

  static Future<OcrResult> scan(File file) async {
    TextRecognizer? recognizer;
    try {
      final instance = TextRecognizer(script: TextRecognitionScript.latin);
      recognizer = instance;
      final recognized = await instance.processImage(InputImage.fromFile(file));
      final rawText = recognized.text;
      if (rawText.trim().isEmpty) return const OcrResult();
      return OcrResult(
        extractedNumber: _extractLicenseNumber(rawText),
        extractedExpiry: _extractExpiry(rawText),
        extractedName: _extractName(rawText),
        rawText: rawText,
      );
    } catch (_) {
      // OCR is advisory; caller can continue with manual review.
      return const OcrResult();
    } finally {
      if (recognizer != null) {
        try {
          await recognizer.close();
        } catch (_) {
          // Ignore native cleanup failures as well.
        }
      }
    }
  }

  static OcrComparison compare(
    String typedNumber,
    String typedExpiry,
    String accountName,
    OcrResult result,
  ) {
    try {
      final number = result.extractedNumber;
      final expiry = result.extractedExpiry;
      final name = result.extractedName;
      return OcrComparison(
        licenseNumber: OcrFieldMatch(
          matched: number != null && _numbersMatch(typedNumber, number),
          extractedValue: number,
        ),
        expiryDate: OcrFieldMatch(
          matched: expiry != null &&
              _parseDate(typedExpiry) != null &&
              _parseDate(typedExpiry) == _parseDate(expiry),
          extractedValue: expiry,
        ),
        name: OcrFieldMatch(
          matched: name != null && _namesMatch(accountName, name),
          extractedValue: name,
        ),
      );
    } catch (_) {
      return const OcrComparison(
        licenseNumber: OcrFieldMatch(matched: false),
        expiryDate: OcrFieldMatch(matched: false),
        name: OcrFieldMatch(matched: false),
      );
    }
  }

  static String? _extractLicenseNumber(String rawText) {
    final lines = rawText.split(RegExp(r'[\r\n]+'));
    final labeledPattern = RegExp(
      r'(?:licen[cs]e|lic\.?|\bdl\b)\s*(?:no\.?|number)?\s*[:#-]?\s*([A-Z0-9][A-Z0-9 -]{4,24})',
      caseSensitive: false,
    );
    for (final line in lines) {
      final match = labeledPattern.firstMatch(line);
      if (match != null) {
        final candidate = _cleanLicenseNumber(match.group(1) ?? '');
        if (candidate.length >= 5) return candidate;
      }
    }

    final tokenPattern = RegExp(
      r'\b[A-Z0-9]{2,8}(?:[- ]?[A-Z0-9]{2,8}){1,2}\b',
      caseSensitive: false,
    );
    for (final line in lines) {
      if (RegExp(r'\b(name|expiry|expires|valid|date|dob)\b', caseSensitive: false)
          .hasMatch(line)) {
        continue;
      }
      for (final match in tokenPattern.allMatches(line)) {
        final candidate = _cleanLicenseNumber(match.group(0) ?? '');
        if (candidate.length >= 6 &&
            RegExp(r'[A-Z]', caseSensitive: false).hasMatch(candidate) &&
            RegExp(r'\d').hasMatch(candidate)) {
          return candidate;
        }
      }
    }
    return null;
  }

  static String? _extractExpiry(String rawText) {
    final datePattern = RegExp(
      r'\b(?:\d{1,2}[./-]\d{1,2}[./-]\d{4}|\d{4}-\d{1,2}-\d{1,2})\b',
    );
    final lines = rawText.split(RegExp(r'[\r\n]+'));
    final expiryLines = lines.where(
      (line) => RegExp(r'\b(exp|expiry|expires|valid until)\b', caseSensitive: false)
          .hasMatch(line),
    );
    for (final line in expiryLines) {
      for (final match in datePattern.allMatches(line)) {
        final normalized = _formatDate(match.group(0)!);
        if (normalized != null) return normalized;
      }
    }
    final dates = datePattern.allMatches(rawText).toList();
    for (final match in dates.reversed) {
      final normalized = _formatDate(match.group(0)!);
      if (normalized != null) return normalized;
    }
    return null;
  }

  static String? _extractName(String rawText) {
    final lines = rawText.split(RegExp(r'[\r\n]+'));
    final namePattern = RegExp(
      r'(?:holder\s*name|name)\s*[:#-]?\s*(.*)$',
      caseSensitive: false,
    );
    for (var index = 0; index < lines.length; index++) {
      final match = namePattern.firstMatch(lines[index].trim());
      if (match == null) continue;
      final sameLine = _cleanName(match.group(1) ?? '');
      if (sameLine.isNotEmpty) return sameLine;
      for (var next = index + 1; next < lines.length; next++) {
        final nextLine = _cleanName(lines[next]);
        if (nextLine.isEmpty) continue;
        if (!_looksLikeFieldLabel(nextLine)) return nextLine;
        break;
      }
    }
    return null;
  }

  static bool _looksLikeFieldLabel(String value) => RegExp(
        r'\b(license|licence|expiry|expires|valid|dob|date|address|blood)\b',
        caseSensitive: false,
      ).hasMatch(value);

  static String _cleanLicenseNumber(String value) =>
      value.replaceAll(RegExp(r'[^A-Z0-9]'), '').toUpperCase();

  static String _cleanName(String value) => value
      .replaceAll(RegExp(r'[^A-Z ]', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .toUpperCase();

  static bool _numbersMatch(String typed, String extracted) {
    final a = _cleanLicenseNumber(typed);
    final b = _cleanLicenseNumber(extracted);
    return a.isNotEmpty && b.isNotEmpty && _editDistance(a, b) <= 2;
  }

  static bool _namesMatch(String typed, String extracted) {
    final a = _cleanName(typed).replaceAll(' ', '');
    final b = _cleanName(extracted).replaceAll(' ', '');
    return a.isNotEmpty && b.isNotEmpty && _editDistance(a, b) <= 2;
  }

  static int _editDistance(String a, String b) {
    final previous = List<int>.generate(b.length + 1, (index) => index);
    for (var i = 1; i <= a.length; i++) {
      var diagonal = previous[0];
      previous[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final above = previous[j];
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        previous[j] = [previous[j] + 1, previous[j - 1] + 1, diagonal + cost]
            .reduce((x, y) => x < y ? x : y);
        diagonal = above;
      }
    }
    return previous[b.length];
  }

  static DateTime? _parseDate(String value) {
    final input = value.trim();
    final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(input);
    if (iso != null) {
      return _validDate(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }
    final local = RegExp(r'^(\d{1,2})[./-](\d{1,2})[./-](\d{4})$')
        .firstMatch(input);
    if (local == null) return null;
    return _validDate(
      int.parse(local.group(3)!),
      int.parse(local.group(2)!),
      int.parse(local.group(1)!),
    );
  }

  static String? _formatDate(String input) {
    final parsed = _parseDate(input);
    if (parsed == null) return null;
    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
  }

  static DateTime? _validDate(int year, int month, int day) {
    try {
      final date = DateTime(year, month, day);
      if (date.year != year || date.month != month || date.day != day) return null;
      return DateTime(year, month, day);
    } catch (_) {
      return null;
    }
  }
}
