import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as xl;

import '../../core/money/inr_formatter.dart';
import '../../core/privacy/fingerprint.dart';
import '../entities/transaction.dart';

class ParsedImportRow {
  const ParsedImportRow({
    required this.rowIndex,
    required this.occurredAt,
    required this.merchant,
    required this.amountPaise,
    required this.type,
    required this.suggestedCategoryId,
    required this.confidence,
    required this.isDuplicate,
    required this.isAmbiguous,
    required this.fingerprint,
    this.approved = true,
    this.rawLine = '',
  });

  final int rowIndex;
  final DateTime occurredAt;
  final String merchant;
  final int amountPaise;
  final TransactionType type;
  final String suggestedCategoryId;
  final String confidence; // High, Medium, Low
  final bool isDuplicate;
  final bool isAmbiguous;
  final String fingerprint;
  final bool approved;
  final String rawLine;

  ParsedImportRow copyWith({
    TransactionType? type,
    String? suggestedCategoryId,
    bool? approved,
    bool? isAmbiguous,
  }) {
    return ParsedImportRow(
      rowIndex: rowIndex,
      occurredAt: occurredAt,
      merchant: merchant,
      amountPaise: amountPaise,
      type: type ?? this.type,
      suggestedCategoryId: suggestedCategoryId ?? this.suggestedCategoryId,
      confidence: confidence,
      isDuplicate: isDuplicate,
      isAmbiguous: isAmbiguous ?? this.isAmbiguous,
      fingerprint: fingerprint,
      approved: approved ?? this.approved,
      rawLine: rawLine,
    );
  }
}

class ImportParseResult {
  const ImportParseResult({
    required this.fileHash,
    required this.rows,
    required this.warnings,
  });

  final String fileHash;
  final List<ParsedImportRow> rows;
  final List<String> warnings;
}

class StatementImportEngine {
  const StatementImportEngine._();

  static ImportParseResult parseCsv({
    required Uint8List bytes,
    required String accountId,
    required Set<String> existingFingerprints,
  }) {
    final fileHash = FingerprintUtil.computeFileHash(bytes);
    final text = utf8
        .decode(bytes, allowMalformed: true)
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final lines = const LineSplitter()
        .convert(text)
        .where((l) => l.trim().isNotEmpty)
        .toList();
    final rows = lines.map(_parseCsvLine).toList();
    return _normalizeTable(
      table: rows,
      fileHash: fileHash,
      accountId: accountId,
      existingFingerprints: existingFingerprints,
    );
  }

  static List<String> _parseCsvLine(String line) {
    final List<String> fields = [];
    final StringBuffer current = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        fields.add(current.toString().trim());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    fields.add(current.toString().trim());
    return fields;
  }

  static ImportParseResult parseExcel({
    required Uint8List bytes,
    required String accountId,
    required Set<String> existingFingerprints,
  }) {
    final fileHash = FingerprintUtil.computeFileHash(bytes);
    final excel = xl.Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) {
      return ImportParseResult(
        fileHash: fileHash,
        rows: const [],
        warnings: const ['No sheets found in Excel workbook.'],
      );
    }
    final firstSheet = excel.tables.values.first;
    final table = firstSheet.rows
        .map((r) => r.map((c) => c?.value?.toString() ?? '').toList())
        .toList();
    return _normalizeTable(
      table: table,
      fileHash: fileHash,
      accountId: accountId,
      existingFingerprints: existingFingerprints,
    );
  }

  /// Lightweight local PDF text extractor for standard uncompressed/text PDFs.
  /// If scanned or compressed streams yield no rows, instructs user to export CSV.
  static ImportParseResult parsePdfText({
    required Uint8List bytes,
    required String accountId,
    required Set<String> existingFingerprints,
  }) {
    final fileHash = FingerprintUtil.computeFileHash(bytes);
    final raw = latin1.decode(bytes, allowInvalid: true);
    final matches = RegExp(r'\(([^()]{3,120})\)').allMatches(raw);
    final lines = matches.map((m) => m.group(1)!.trim()).toList();

    final List<ParsedImportRow> parsed = [];
    int idx = 0;
    for (final line in lines) {
      final dateMatch =
          RegExp(r'(\d{2}[/-]\d{2}[/-]\d{2,4}|\d{4}-\d{2}-\d{2})')
              .firstMatch(line);
      final amtMatch =
          RegExp(r'([+-]?\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)').allMatches(line);
      if (dateMatch != null && amtMatch.isNotEmpty) {
        final dt = _tryParseDate(dateMatch.group(1)!);
        final amt = InrFormatter.parseToPaise(amtMatch.last.group(1)!);
        if (dt != null && amt != null && amt > 0) {
          idx++;
          final isCredit = line.toLowerCase().contains('cr') ||
              line.toLowerCase().contains('credit') ||
              line.toLowerCase().contains('salary');
          final type =
              isCredit ? TransactionType.income : TransactionType.expense;
          final cat = categorizeMerchant(line, type);
          final fp = FingerprintUtil.computeTransactionFingerprint(
            accountId: accountId,
            occurredAt: dt,
            amountPaise: amt,
            typeName: type.name,
            merchant: line,
          );
          final dup = existingFingerprints.contains(fp);
          parsed.add(
            ParsedImportRow(
              rowIndex: idx,
              occurredAt: dt,
              merchant: line.length > 60 ? line.substring(0, 60) : line,
              amountPaise: amt,
              type: type,
              suggestedCategoryId: cat.$1,
              confidence: 'Low',
              isDuplicate: dup,
              isAmbiguous: true,
              fingerprint: fp,
              approved: false,
              rawLine: line,
            ),
          );
        }
      }
    }

    return ImportParseResult(
      fileHash: fileHash,
      rows: parsed,
      warnings: parsed.isEmpty
          ? const [
              'No plain-text transactions detected in this PDF (it may be scanned or Flate-compressed). Please export a CSV statement from your bank for 100% accurate parsing.'
            ]
          : const [
              'PDF rows are marked for manual confirmation before posting.'
            ],
    );
  }

  static ImportParseResult _normalizeTable({
    required List<List<dynamic>> table,
    required String fileHash,
    required String accountId,
    required Set<String> existingFingerprints,
  }) {
    if (table.isEmpty) {
      return ImportParseResult(
        fileHash: fileHash,
        rows: const [],
        warnings: const ['File is empty.'],
      );
    }

    final header =
        table.first.map((e) => e.toString().trim().toLowerCase()).toList();
    int dateCol = _findColumn(header, ['date', 'txn date', 'value date', 'occurred']);
    int descCol = _findColumn(header, ['description', 'narration', 'merchant', 'particulars', 'remarks']);
    int debitCol = _findColumn(header, ['debit', 'withdrawal', 'dr']);
    int creditCol = _findColumn(header, ['credit', 'deposit', 'cr']);
    int amountCol = _findColumn(header, ['amount', 'amt', 'value']);

    final List<String> warnings = [];
    if (dateCol == -1) {
      dateCol = 0;
      warnings.add('Date column auto-mapped to column 1.');
    }
    if (descCol == -1) {
      descCol = header.length > 1 ? 1 : 0;
      warnings.add('Merchant/Narration auto-mapped to column ${descCol + 1}.');
    }

    final List<ParsedImportRow> result = [];
    for (int i = 1; i < table.length; i++) {
      final row = table[i];
      if (row.isEmpty) continue;
      final dateRaw = dateCol < row.length ? row[dateCol].toString().trim() : '';
      final descRaw = descCol < row.length ? row[descCol].toString().trim() : '';
      final dt = _tryParseDate(dateRaw);
      if (dt == null) {
        continue;
      }

      int? amountPaise;
      TransactionType type = TransactionType.expense;
      bool ambiguous = false;

      if (debitCol != -1 || creditCol != -1) {
        final debitStr =
            debitCol != -1 && debitCol < row.length ? row[debitCol].toString() : '';
        final creditStr =
            creditCol != -1 && creditCol < row.length ? row[creditCol].toString() : '';
        final debitPaise = InrFormatter.parseToPaise(debitStr) ?? 0;
        final creditPaise = InrFormatter.parseToPaise(creditStr) ?? 0;
        if (debitPaise > 0 && creditPaise == 0) {
          amountPaise = debitPaise;
          type = TransactionType.expense;
        } else if (creditPaise > 0 && debitPaise == 0) {
          amountPaise = creditPaise;
          type = TransactionType.income;
        } else {
          ambiguous = true;
          amountPaise = debitPaise > 0 ? debitPaise : creditPaise;
        }
      } else if (amountCol != -1 && amountCol < row.length) {
        final parsed = InrFormatter.parseToPaise(row[amountCol].toString());
        if (parsed != null) {
          if (parsed < 0) {
            amountPaise = parsed.abs();
            type = TransactionType.expense;
          } else {
            amountPaise = parsed;
            type = descRaw.toLowerCase().contains('salary') ||
                    descRaw.toLowerCase().contains('cr')
                ? TransactionType.income
                : TransactionType.expense;
          }
        }
      }

      if (amountPaise == null || amountPaise <= 0) {
        continue;
      }

      final cat = categorizeMerchant(descRaw, type);
      final fp = FingerprintUtil.computeTransactionFingerprint(
        accountId: accountId,
        occurredAt: dt,
        amountPaise: amountPaise,
        typeName: type.name,
        merchant: descRaw,
      );
      final isDup = existingFingerprints.contains(fp);

      result.add(
        ParsedImportRow(
          rowIndex: i,
          occurredAt: dt,
          merchant: descRaw.isEmpty ? 'Imported Entry #$i' : descRaw,
          amountPaise: amountPaise,
          type: type,
          suggestedCategoryId: cat.$1,
          confidence: cat.$2,
          isDuplicate: isDup,
          isAmbiguous: ambiguous || cat.$2 == 'Low',
          fingerprint: fp,
          approved: !isDup && !ambiguous,
          rawLine: row.join(' | '),
        ),
      );
    }

    return ImportParseResult(
      fileHash: fileHash,
      rows: result,
      warnings: warnings,
    );
  }

  static int _findColumn(List<String> header, List<String> candidates) {
    for (int i = 0; i < header.length; i++) {
      final h = header[i];
      for (final c in candidates) {
        if (h == c || RegExp('\\b${RegExp.escape(c)}\\b').hasMatch(h)) {
          return i;
        }
      }
    }
    return -1;
  }

  static DateTime? _tryParseDate(String input) {
    final s = input.trim();
    if (s.isEmpty) return null;
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;

    final dmy = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})$').firstMatch(s);
    if (dmy != null) {
      final d = int.parse(dmy.group(1)!);
      final m = int.parse(dmy.group(2)!);
      var y = int.parse(dmy.group(3)!);
      if (y < 100) y += 2000;
      if (m >= 1 && m <= 12 && d >= 1 && d <= 31) {
        return DateTime(y, m, d);
      }
    }
    return null;
  }

  /// Deterministic keyword-based merchant categorizer returning (categoryId, confidence).
  static (String, String) categorizeMerchant(
    String merchant,
    TransactionType type,
  ) {
    final m = merchant.toLowerCase();
    if (type == TransactionType.income) {
      if (m.contains('salary') || m.contains('payroll')) {
        return ('salary', 'High');
      }
      if (m.contains('invoice') || m.contains('client') || m.contains('business')) {
        return ('business_income', 'High');
      }
      return ('other_income', 'Medium');
    }

    if (m.contains('sip') || m.contains('mutual fund') || m.contains('zerodha') || m.contains('groww')) {
      return ('investments', 'High');
    }
    if (m.contains('rent') || m.contains('landlord')) return ('rent', 'High');
    if (m.contains('electric') || m.contains('bescom') || m.contains('tata power')) {
      return ('electricity', 'High');
    }
    if (m.contains('airtel') || m.contains('jio') || m.contains('act fibernet')) {
      return ('internet', 'High');
    }
    if (m.contains('bigbasket') || m.contains('blinkit') || m.contains('dmart') || m.contains('grocery')) {
      return ('groceries', 'High');
    }
    if (m.contains('amazon') || m.contains('flipkart') || m.contains('myntra')) {
      return ('shopping', 'High');
    }
    if (m.contains('netflix') || m.contains('spotify') || m.contains('hotstar')) {
      return ('entertainment', 'High');
    }
    if (m.contains('school') || m.contains('tuition') || m.contains('udemy')) {
      return ('education', 'High');
    }
    if (m.contains('apollo') || m.contains('pharma') || m.contains('hospital')) {
      return ('medical', 'High');
    }
    if (m.contains('uber') || m.contains('ola') || m.contains('irctc') || m.contains('indigo')) {
      return ('travel', 'High');
    }
    if (m.contains('lic') || m.contains('insurance')) return ('insurance', 'High');
    return ('miscellaneous', 'Low');
  }
}
