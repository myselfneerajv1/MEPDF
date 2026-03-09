/// About screen: app info, version, credits, links.
///
/// Reference: UI/UX §settings
library;

import 'package:flutter/material.dart';
import 'package:pdf_pro_editor/core/constants/app_constants.dart';
import 'package:pdf_pro_editor/core/extensions/context_extensions.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // App icon + name
          Center(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: context.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.picture_as_pdf,
                      size: 40, color: context.colorScheme.primary),
                ),
                const SizedBox(height: 12),
                Text(AppConstants.appName,
                    style: context.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text('Version 1.0.0',
                    style: context.textTheme.bodyMedium
                        ?.copyWith(color: context.colorScheme.outline)),
                const SizedBox(height: 4),
                Text('Complete offline PDF editor & reader',
                    style: context.textTheme.bodySmall
                        ?.copyWith(color: context.colorScheme.outline)),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Features
          Card(
            child: Column(
              children: [
                _InfoTile(Icons.merge, 'Merge PDFs', 'Combine multiple files'),
                _InfoTile(Icons.call_split, 'Split PDF', 'Extract page ranges'),
                _InfoTile(Icons.compress, 'Compress', 'Reduce file size'),
                _InfoTile(Icons.lock, 'Encrypt', 'Password protection'),
                _InfoTile(Icons.water, 'Watermark', 'Add text watermarks'),
                _InfoTile(Icons.image, 'Convert', 'Images to PDF'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Legal
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms of Service'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Open Source Licenses'),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: AppConstants.appName,
                    applicationVersion: '1.0.0',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Contact
          Card(
            child: ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Contact Support'),
              subtitle: Text(AppConstants.supportEmail),
              onTap: () {},
            ),
          ),

          const SizedBox(height: 24),
          Center(
            child: Text(
              'Made with ❤️ in India',
              style: context.textTheme.bodySmall
                  ?.copyWith(color: context.colorScheme.outline),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _InfoTile(this.icon, this.title, this.subtitle);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: context.colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      dense: true,
    );
  }
}
