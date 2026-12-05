import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../localization.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const applicationName = 'Movie Catalog';
  // Keep the default in sync with pubspec.yaml for ordinary local builds.
  static const version = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );
  static const repositoryUrl = 'https://github.com/lgtsnck/pmu-movie-catalog';
  static const attribution =
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  Future<void> _copyRepository(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Clipboard.setData(const ClipboardData(text: repositoryUrl));
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
      }
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.linkCopyError)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.about)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/icons/app_icon.png',
                  key: const ValueKey('about-app-icon'),
                  width: 112,
                  height: 112,
                  semanticLabel: applicationName,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              applicationName,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
            Text(
              l10n.aboutVersion(version),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.aboutDescription,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.aboutCourse, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            const Divider(),
            Text(l10n.dataSource, style: textTheme.titleLarge),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF101619),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.asset(
                  'assets/branding/tmdb_logo.png',
                  key: const ValueKey('about-tmdb-logo'),
                  width: 132,
                  fit: BoxFit.contain,
                  semanticLabel: 'The Movie Database (TMDB)',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.tmdbDescription),
            const SizedBox(height: 6),
            Text(attribution, style: textTheme.bodyMedium),
            const SizedBox(height: 4),
            const SelectableText('https://www.themoviedb.org'),
            const SizedBox(height: 12),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.code),
              title: Text(l10n.sourceCode),
              subtitle: Text(l10n.copyRepository),
              trailing: const Icon(Icons.copy),
              key: const ValueKey('copy-repository-link'),
              onTap: () => _copyRepository(context),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.componentLicenses),
              trailing: const Icon(Icons.chevron_right),
              key: const ValueKey('component-licenses'),
              onTap: () => showLicensePage(
                context: context,
                applicationName: applicationName,
                applicationVersion: version,
                applicationIcon: Image.asset(
                  'assets/icons/app_icon.png',
                  width: 48,
                  height: 48,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
