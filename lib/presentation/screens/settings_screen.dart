import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/app_settings.dart';
import '../bloc/settings/settings_cubit.dart';
import '../localization.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settings)),
    body: SafeArea(
      child: BlocConsumer<SettingsCubit, SettingsState>(
        listenWhen: (_, current) => current.failed,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.settingsSaveError)),
          );
        },
        builder: (context, state) {
          final l10n = context.l10n;
          final cubit = context.read<SettingsCubit>();
          final textTheme = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.language, style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final language in AppLanguage.values)
                    ChoiceChip(
                      key: ValueKey('language-${language.name}'),
                      label: Text(
                        language == AppLanguage.russian
                            ? l10n.russian
                            : l10n.english,
                      ),
                      selected: state.settings.language == language,
                      onSelected: state.saving
                          ? null
                          : (selected) {
                              if (selected) cubit.setLanguage(language);
                            },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(l10n.languageHint, style: textTheme.bodySmall),
              const SizedBox(height: 24),
              Text(l10n.appearance, style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final appearance in AppAppearance.values)
                    ChoiceChip(
                      key: ValueKey('theme-${appearance.name}'),
                      label: Text(switch (appearance) {
                        AppAppearance.dark => l10n.darkTheme,
                        AppAppearance.light => l10n.lightTheme,
                        AppAppearance.system => l10n.systemTheme,
                      }),
                      selected: state.settings.appearance == appearance,
                      onSelected: state.saving
                          ? null
                          : (selected) {
                              if (selected) cubit.setAppearance(appearance);
                            },
                    ),
                ],
              ),
              if (state.saving) const LinearProgressIndicator(),
              const SizedBox(height: 24),
              const Divider(),
              ListTile(
                key: const ValueKey('open-about'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.about),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
