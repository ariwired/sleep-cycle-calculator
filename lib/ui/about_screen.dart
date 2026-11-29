import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/formatting.dart';
import '../core/sources.dart';
import '../core/theme.dart';
import '../domain/sleep_quality.dart';
import '../l10n/app_localizations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppLocalizations.of(context).linkCopied;
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: url));
      messenger.showSnackBar(SnackBar(content: Text(copied)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = theme.textTheme.bodyLarge?.copyWith(
      color: scheme.onSurfaceVariant,
      height: 1.5,
    );

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 8),
      child: Text(text, style: theme.textTheme.titleLarge),
    );

    String qualityText(SleepQuality q) => switch (q) {
      SleepQuality.ideal => l10n.aboutColorsIdeal,
      SleepQuality.acceptable => l10n.aboutColorsAcceptable,
      SleepQuality.poor => l10n.aboutColorsPoor,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: [
                heading(l10n.aboutHowTitle),
                Text(l10n.aboutHowBody, style: body),
                heading(l10n.aboutColorsTitle),
                for (final q in SleepQuality.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(q.icon, color: q.color),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${q.label(l10n)}: ',
                                  style: TextStyle(
                                    color: q.color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(text: qualityText(q)),
                              ],
                            ),
                            style: body,
                          ),
                        ),
                      ],
                    ),
                  ),
                heading(l10n.aboutLimitsTitle),
                Text(l10n.aboutLimitsBody, style: body),
                heading(l10n.aboutSourcesTitle),
                for (final source in sources)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.menu_book_rounded,
                      color: scheme.primary,
                    ),
                    title: Text(source.title),
                    subtitle: Text(source.publisher),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => _open(context, source.url),
                  ),
                const SizedBox(height: 24),
                Text(
                  l10n.aboutVersion(appVersion),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
