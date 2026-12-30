import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/arthai_theme.dart';
import '../../data/repositories/arthai_store.dart';
import '../../domain/engines/ai_cfo_engine.dart';
import '../../domain/engines/report_export_engine.dart';
import '../../shared/widgets/depth_3d.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(arthAIProvider).notifications;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const ScreenPageHeader(
          title: 'Notifications & Alerts',
          subtitle: 'Recent sync, import & budget notices',
          icon: Icons.notifications_rounded,
          accentColor: ArthAIColors.goldBright,
        ),
        if (notes.isEmpty)
          const Depth3DCard(
            padding: EdgeInsets.all(24),
            child: Text('No notifications.'),
          ),
        ...notes.map((n) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Depth3DCard(
                padding: EdgeInsets.zero,
                borderRadius: 16,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        ArthAIColors.emeraldGrowth.withValues(alpha: 0.16),
                    child: const Icon(Icons.notifications_active_outlined,
                        color: ArthAIColors.emeraldGrowth, size: 18),
                  ),
                  title: Text(n),
                ),
              ),
            )),
      ],
    );
  }
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _ollamaUrlCtrl = TextEditingController();
  final _ollamaModelCtrl = TextEditingController();
  final _byokUrlCtrl = TextEditingController();
  final _byokKeyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cfg = ref.read(arthAIProvider).aiConfig;
    _ollamaUrlCtrl.text = cfg.ollamaBaseUrl;
    _ollamaModelCtrl.text = cfg.ollamaModel;
    _byokUrlCtrl.text = cfg.byokEndpoint;
    _byokKeyCtrl.text = cfg.byokApiKey;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arthAIProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const ScreenPageHeader(
          title: 'Settings',
          subtitle: 'Theme, optional AI provider & account controls',
          icon: Icons.settings_rounded,
          accentColor: ArthAIColors.electricCyan,
        ),
        Depth3DCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Appearance',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                      value: ThemeMode.dark, label: Text('Deep Navy')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(
                      value: ThemeMode.system, label: Text('System')),
                ],
                selected: {state.themeMode},
                onSelectionChanged: (s) =>
                    ref.read(arthAIProvider.notifier).setThemeMode(s.first),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Depth3DCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AI CFO Provider (Optional • ₹0)',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: state.aiConfig.mode,
                items: const [
                  DropdownMenuItem(
                      value: 'none',
                      child: Text('None (Deterministic Only)')),
                  DropdownMenuItem(
                      value: 'ollama',
                      child: Text('Local Ollama (Windows 11 / LAN)')),
                  DropdownMenuItem(
                      value: 'byok',
                      child: Text('BYOK Free Cloud Endpoint')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    ref.read(arthAIProvider.notifier).updateAiConfig(
                          AiProviderConfig(
                            mode: v,
                            ollamaBaseUrl: _ollamaUrlCtrl.text.trim(),
                            ollamaModel: _ollamaModelCtrl.text.trim(),
                            byokEndpoint: _byokUrlCtrl.text.trim(),
                            byokApiKey: _byokKeyCtrl.text.trim(),
                            hasUserConsent: state.aiConfig.hasUserConsent,
                          ),
                        );
                  }
                },
              ),
              const SizedBox(height: 10),
              if (state.aiConfig.mode == 'ollama') ...[
                TextField(
                  controller: _ollamaUrlCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Ollama URL (e.g. http://127.0.0.1:11434)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _ollamaModelCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Small Model (e.g. qwen2.5:3b)'),
                ),
              ],
              if (state.aiConfig.mode == 'byok') ...[
                TextField(
                  controller: _byokUrlCtrl,
                  decoration: const InputDecoration(
                      labelText: 'OpenAI-compatible Endpoint'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _byokKeyCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'API Key (Kept in memory)'),
                ),
              ],
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: state.aiConfig.hasUserConsent,
                onChanged: (v) {
                  ref.read(arthAIProvider.notifier).updateAiConfig(
                        AiProviderConfig(
                          mode: state.aiConfig.mode,
                          ollamaBaseUrl: _ollamaUrlCtrl.text.trim(),
                          ollamaModel: _ollamaModelCtrl.text.trim(),
                          byokEndpoint: _byokUrlCtrl.text.trim(),
                          byokApiKey: _byokKeyCtrl.text.trim(),
                          hasUserConsent: v ?? false,
                        ),
                      );
                },
                title: const Text(
                  'Consent to send minimal aggregated financial facts to selected AI provider',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Depth3DCard(
          padding: EdgeInsets.zero,
          borderRadius: 18,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.shield_outlined,
                    color: ArthAIColors.emeraldGrowth),
                title: const Text('Privacy & Security'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go('/settings/privacy'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.download_outlined,
                    color: ArthAIColors.goldBright),
                title: const Text('Data Export (JSON & CSV)'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go('/settings/export'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded,
                    color: ArthAIColors.coral),
                title: const Text('Sign Out / Switch Account'),
                onTap: () async {
                  await ref.read(arthAIProvider.notifier).signOut();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PrivacySecurityScreen extends ConsumerWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const ScreenPageHeader(
          title: 'Privacy & Security',
          subtitle: 'UID-isolated storage & zero credential retention',
          icon: Icons.shield_rounded,
          accentColor: ArthAIColors.emeraldGrowth,
        ),
        Depth3DCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.lock_outline_rounded,
                    color: ArthAIColors.emeraldGrowth),
                title: Text('UID-Isolated Cloud Storage'),
                subtitle: Text(
                    'Firestore rules enforce request.auth.uid == uid on every path under /users/{uid}.'),
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.credit_card_off_rounded,
                    color: ArthAIColors.goldBright),
                title: Text('Zero Credential Storage'),
                subtitle: Text(
                    'ArthAI never stores bank passwords, OTPs, UPI PINs, CVVs, or full card numbers.'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.verified_user_outlined,
                    color: ArthAIColors.electricCyan),
                title: const Text('Privacy Consent'),
                subtitle: Text(state.privacyConsentGiven
                    ? 'Consent recorded'
                    : 'Consent pending'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: ArthAIColors.coral,
                    foregroundColor: Colors.white),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete All Financial Data?'),
                      content: const Text(
                          'This permanently deletes your local ledger and cloud records.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel')),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete Everything'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await ref
                        .read(arthAIProvider.notifier)
                        .clearAllUserData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All user data deleted.')),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.delete_forever_rounded),
                label: const Text('Delete All My Data'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DataExportScreen extends ConsumerWidget {
  const DataExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(arthAIProvider);
    final csvData =
        ReportExportEngine.exportTransactionsCsv(state.transactions);
    final jsonBackup = ref.read(arthAIProvider.notifier).exportFullJsonBackup();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const ScreenPageHeader(
          title: 'Data Export',
          subtitle: 'Export your complete ArthAI ledger anytime. Zero lock-in.',
          icon: Icons.download_rounded,
          accentColor: ArthAIColors.goldBright,
        ),
        Depth3DCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Transactions CSV (${state.transactions.length} rows)',
                  style: const TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ArthAIColors.emeraldGrowth,
                  foregroundColor: ArthAIColors.deepNavy,
                ),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: csvData));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('CSV ledger copied to clipboard.')),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy Transactions CSV'),
              ),
              const Divider(height: 24),
              const Text('Full JSON Backup (All Collections)',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: jsonBackup));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Full JSON backup copied to clipboard.')),
                    );
                  }
                },
                icon: const Icon(Icons.data_object_rounded, size: 18),
                label: const Text('Copy Full JSON Backup'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
