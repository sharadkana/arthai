import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/arthai_theme.dart';
import '../../core/money/inr_formatter.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/engines/statement_import_engine.dart';
import '../../domain/entities/transaction.dart';
import '../../shared/widgets/depth_3d.dart';

class ImportCentreScreen extends ConsumerStatefulWidget {
  const ImportCentreScreen({super.key});

  @override
  ConsumerState<ImportCentreScreen> createState() => _ImportCentreScreenState();
}

class _ImportCentreScreenState extends ConsumerState<ImportCentreScreen> {
  String? _selectedAccountId;
  String? _fileName;
  ImportParseResult? _parseResult;
  List<ParsedImportRow> _rows = [];

  Future<void> _pickFile() async {
    final state = ref.read(arthAIProvider);
    final accId = _selectedAccountId ??
        (state.accounts.isNotEmpty ? state.accounts.first.id : 'acc_hdfc_sal');

    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx', 'pdf'],
    );
    if (files.isEmpty) return;

    final file = files.first;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return;

    final existingFps = state.transactions.map((t) => t.fingerprint).toSet();
    final ext = (file.extension ?? '').toLowerCase();

    ImportParseResult parsed;
    if (ext == 'csv') {
      parsed = StatementImportEngine.parseCsv(
        bytes: bytes,
        accountId: accId,
        existingFingerprints: existingFps,
      );
    } else if (ext == 'xlsx') {
      parsed = StatementImportEngine.parseExcel(
        bytes: bytes,
        accountId: accId,
        existingFingerprints: existingFps,
      );
    } else {
      parsed = StatementImportEngine.parsePdfText(
        bytes: bytes,
        accountId: accId,
        existingFingerprints: existingFps,
      );
    }

    setState(() {
      _selectedAccountId = accId;
      _fileName = file.name;
      _parseResult = parsed;
      _rows = parsed.rows;
    });
  }

  void _approveAndPost() {
    final state = ref.read(arthAIProvider);
    final accId = _selectedAccountId ??
        (state.accounts.isNotEmpty ? state.accounts.first.id : 'acc_hdfc_sal');
    final now = DateTime.now();

    final toPost = _rows.where((r) => r.approved && !r.isDuplicate).map((r) {
      return TransactionEntity(
        id: 'imp_${const Uuid().v4().substring(0, 8)}',
        accountId: accId,
        type: r.type,
        paymentMode: PaymentMode.bank,
        amountPaise: r.amountPaise,
        occurredAt: r.occurredAt,
        categoryId: r.suggestedCategoryId,
        merchant: r.merchant,
        fingerprint: r.fingerprint,
        source: _fileName?.split('.').last ?? 'csv',
        createdAt: now,
        updatedAt: now,
      );
    }).toList();

    ref.read(arthAIProvider.notifier).postImportedTransactions(toPost);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Posted ${toPost.length} verified transactions to ledger.'),
      ),
    );
    context.go('/transactions');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arthAIProvider);
    final accId = _selectedAccountId ??
        (state.accounts.isNotEmpty ? state.accounts.first.id : null);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const ScreenPageHeader(
          title: 'Statement Import Centre',
          subtitle:
              'Local-first CSV, Excel & PDF parsing with SHA-256 duplicate protection.',
          icon: Icons.upload_file_rounded,
          accentColor: ArthAIColors.electricCyan,
        ),
        Depth3DCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 18,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (state.accounts.isNotEmpty)
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<String>(
                    initialValue: accId,
                    decoration:
                        const InputDecoration(labelText: 'Target Account'),
                    items: state.accounts
                        .map((a) =>
                            DropdownMenuItem(value: a.id, child: Text(a.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedAccountId = v),
                  ),
                ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ArthAIColors.electricBlue,
                  foregroundColor: Colors.white,
                ),
                onPressed: _pickFile,
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Select CSV / Excel / PDF'),
              ),
              if (_fileName != null)
                Text('Loaded: $_fileName (${_rows.length} rows)',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        if (_parseResult != null && _parseResult!.warnings.isNotEmpty) ...[
          const SizedBox(height: 12),
          Depth3DCard(
            backgroundColor: ArthAIColors.warningSoft,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _parseResult!.warnings
                  .map((w) => Text(w,
                      style: const TextStyle(
                          color: ArthAIColors.textPrimaryLight,
                          fontWeight: FontWeight.w600)))
                  .toList(),
            ),
          ),
        ],
        if (_rows.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Preview: ${_rows.where((r) => r.approved && !r.isDuplicate).length} selected, '
                  '${_rows.where((r) => r.isDuplicate).length} duplicates skipped',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ArthAIColors.emeraldGrowth,
                  foregroundColor: ArthAIColors.deepNavy,
                ),
                onPressed: _approveAndPost,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Approve & Post'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ..._rows.asMap().entries.map((entry) {
            final idx = entry.key;
            final row = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Depth3DCard(
                padding: EdgeInsets.zero,
                borderRadius: 14,
                child: CheckboxListTile(
                  value: row.approved && !row.isDuplicate,
                  onChanged: row.isDuplicate
                      ? null
                      : (v) {
                          setState(() {
                            _rows[idx] = row.copyWith(approved: v ?? false);
                          });
                        },
                  title: Text(row.merchant,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${DateFormat('dd MMM yyyy').format(row.occurredAt)} • ${row.type.label} • ${row.suggestedCategoryId} '
                    '• Confidence: ${row.confidence}'
                    '${row.isDuplicate ? ' • DUPLICATE' : ''}'
                    '${row.isAmbiguous ? ' • REVIEW' : ''}',
                  ),
                  secondary: Text(
                    InrFormatter.format(row.amountPaise),
                    style: ArthAITheme.numericStyle(
                        const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
