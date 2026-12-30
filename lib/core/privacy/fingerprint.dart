import 'dart:convert';
import 'package:crypto/crypto.dart';

class FingerprintUtil {
  const FingerprintUtil._();

  /// Computes a stable SHA-256 fingerprint for duplicate transaction detection.
  static String computeTransactionFingerprint({
    required String accountId,
    required DateTime occurredAt,
    required int amountPaise,
    required String typeName,
    required String merchant,
  }) {
    final dateStr =
        '${occurredAt.year.toString().padLeft(4, '0')}-${occurredAt.month.toString().padLeft(2, '0')}-${occurredAt.day.toString().padLeft(2, '0')}';
    final normalizedMerchant =
        merchant.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final raw =
        '$accountId|$dateStr|$amountPaise|$typeName|$normalizedMerchant';
    return sha256.convert(utf8.encode(raw)).toString();
  }

  static String computeFileHash(List<int> bytes) {
    return sha256.convert(bytes).toString();
  }
}
