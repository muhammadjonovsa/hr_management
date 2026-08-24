import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_settings.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_dialog.dart';

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return SingleChildScrollView(
      child: Panel(
        title: S.t('Созламалар'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionTitle(context, Icons.palette_outlined, S.t('Ташқи кўриниш')),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceTile(
                  icon: Icons.light_mode_outlined,
                  title: S.t('Ёруғ мавзу'),
                  selected: settings.themeMode == ThemeMode.light,
                  onTap: () => settings.setThemeMode(ThemeMode.light),
                ),
                _ChoiceTile(
                  icon: Icons.dark_mode_outlined,
                  title: S.t('Қоронғу мавзу'),
                  selected: settings.themeMode == ThemeMode.dark,
                  onTap: () => settings.setThemeMode(ThemeMode.dark),
                ),
                _ChoiceTile(
                  icon: Icons.brightness_auto_outlined,
                  title: S.t('Тизим билан'),
                  selected: settings.themeMode == ThemeMode.system,
                  onTap: () => settings.setThemeMode(ThemeMode.system),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _sectionTitle(context, Icons.translate, S.t('Тил')),
            const SizedBox(height: 12),
            for (final loc in AppLocale.values)
              _LanguageTile(
                label: loc.label,
                selected: settings.locale == loc,
                onTap: () => settings.setLocale(loc),
              ),
            const SizedBox(height: 12),
            _ResetTile(
              icon: Icons.language,
              title: S.t('Асл тилга қайтариш'),
              onTap: () => settings.setLocale(AppLocale.uz),
            ),
            const SizedBox(height: 28),
            _sectionTitle(context, Icons.restart_alt, S.t('Барча созламаларни асл ҳолатига қайтариш')),
            const SizedBox(height: 12),
            _ResetTile(
              icon: Icons.restart_alt,
              title: S.t('Барча созламаларни асл ҳолатига қайтариш'),
              onTap: () async {
                final confirmed = await showDesktopConfirmDialog(
                  context: context,
                  title: S.t('Созламалар'),
                  message: S.t('Барча созламалар асл ҳолатига қайтарилади. Давом этиш?'),
                  confirmText: S.t('Тасдиқлаш'),
                  confirmColor: AppDesign.primaryBlue,
                );
                if (confirmed == true && context.mounted) {
                  await context.read<AppSettings>().reset();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(S.t('Созламалар сақланди')),
                        backgroundColor: AppDesign.successGreen,
                      ),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 28),
            _sectionTitle(context, Icons.info_outline, S.t('Илова маълумотлари')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppDesign.tableHeaderBg,
                borderRadius: AppDesign.borderRadiusCard,
                border: Border.all(color: AppDesign.borderColor.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HR Management System',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppDesign.textDark)),
                  const SizedBox(height: 6),
                    Text(
                      '${S.t('Илова версияси')}: 1.0.0',
                      style: TextStyle(fontSize: 13, color: AppDesign.textMuted),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppDesign.primaryBlue),
        const SizedBox(width: 8),
        Text(title, style: AppDesign.sectionTitleStyle),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 190,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppDesign.primaryBlue.withValues(alpha: 0.08) : AppDesign.cardWhite,
            borderRadius: AppDesign.borderRadiusButton,
            border: Border.all(
              color: selected ? AppDesign.primaryBlue : AppDesign.borderColor,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: selected ? AppDesign.primaryBlue : AppDesign.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppDesign.primaryBlue : AppDesign.textDark,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, size: 18, color: AppDesign.primaryBlue),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppDesign.primaryBlue.withValues(alpha: 0.08) : AppDesign.cardWhite,
            borderRadius: AppDesign.borderRadiusButton,
            border: Border.all(
              color: selected ? AppDesign.primaryBlue : AppDesign.borderColor,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 20,
                color: selected ? AppDesign.primaryBlue : AppDesign.textMuted,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppDesign.primaryBlue : AppDesign.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResetTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ResetTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppDesign.cardWhite,
            borderRadius: AppDesign.borderRadiusButton,
            border: Border.all(color: AppDesign.borderColor),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppDesign.primaryBlue),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppDesign.primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
