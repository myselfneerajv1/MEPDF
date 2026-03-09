/// Settings screen: theme, reading, storage, and app info.
///
/// Uses Hive-backed SettingsService for persistence.
/// Reference: UI/UX §settings-screen
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pdf_pro_editor/core/constants/route_paths.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';
import 'package:pdf_pro_editor/core/theme/app_theme.dart';
import 'package:pdf_pro_editor/presentation/providers/core/database_providers.dart';
import 'package:pdf_pro_editor/presentation/providers/core/theme_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _recycleBinCount = 0;

  @override
  void initState() {
    super.initState();
    _loadRecycleBinCount();
  }

  Future<void> _loadRecycleBinCount() async {
    final dao = ref.read(recycleBinDaoProvider);
    final count = await dao.getItemCount();
    if (mounted) setState(() => _recycleBinCount = count);
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ── Appearance ──
          _SectionHeader('Appearance'),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Theme'),
            subtitle: Text(switch (currentTheme) {
              AppThemeMode.system => 'System default',
              AppThemeMode.light => 'Light',
              AppThemeMode.dark => 'Dark',
              AppThemeMode.amoled => 'AMOLED Black',
            }),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemePicker(context, ref),
          ),

          const Divider(),

          // ── Reading ──
          _SectionHeader('Reading'),
          SwitchListTile(
            secondary: const Icon(Icons.bookmark_outline),
            title: const Text('Remember Last Page'),
            subtitle: const Text('Resume from where you left off'),
            value: true,
            onChanged: (v) {},
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Default Reading Mode'),
            subtitle: const Text('Day'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          const Divider(),

          // ── Storage ──
          _SectionHeader('Storage'),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Recycle Bin'),
            subtitle: Text('$_recycleBinCount files'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/recycle-bin'),
          ),
          ListTile(
            leading: const Icon(Icons.auto_delete_outlined),
            title: const Text('Auto-purge Period'),
            subtitle: const Text('30 days'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          const Divider(),

          // ── About ──
          _SectionHeader('About'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About PDF Pro'),
            subtitle: const Text('Version 1.0.0'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(RoutePaths.about),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Rate This App'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: const Text('Share App'),
            onTap: () {},
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showThemePicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Text('Choose Theme', style: context.textTheme.titleMedium),
          const SizedBox(height: 8),
          RadioListTile<AppThemeMode>(
            title: const Text('System Default'),
            value: AppThemeMode.system,
            groupValue: ref.read(themeProvider),
            onChanged: (v) {
              ref.read(themeProvider.notifier).setTheme(AppThemeMode.system);
              Navigator.pop(ctx);
            },
          ),
          RadioListTile<AppThemeMode>(
            title: const Text('Light'),
            value: AppThemeMode.light,
            groupValue: ref.read(themeProvider),
            onChanged: (v) {
              ref.read(themeProvider.notifier).setTheme(AppThemeMode.light);
              Navigator.pop(ctx);
            },
          ),
          RadioListTile<AppThemeMode>(
            title: const Text('Dark'),
            value: AppThemeMode.dark,
            groupValue: ref.read(themeProvider),
            onChanged: (v) {
              ref.read(themeProvider.notifier).setTheme(AppThemeMode.dark);
              Navigator.pop(ctx);
            },
          ),
          RadioListTile<AppThemeMode>(
            title: const Text('AMOLED Black'),
            value: AppThemeMode.amoled,
            groupValue: ref.read(themeProvider),
            onChanged: (v) {
              ref.read(themeProvider.notifier).setTheme(AppThemeMode.amoled);
              Navigator.pop(ctx);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: context.textTheme.labelLarge?.copyWith(
          color: context.colorScheme.primary,
        ),
      ),
    );
  }
}
