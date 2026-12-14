import 'package:c_editor/bundled_plugins/level_test_cplugin/lib/src/level_test_localizations.dart';
import 'package:c_editor/data/app_links.dart';
import 'package:c_editor/data/launch_external_url.dart';
import 'package:c_editor/escape_override.dart';
import 'package:c_editor/l10n/app_localizations.dart';
import 'package:c_editor/plugin_api/c_plugin_host.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PatchedGameDownloadDialog extends StatelessWidget {
  const PatchedGameDownloadDialog({
    super.key,
    required this.host,
    required this.links,
  });

  final CPluginHost host;
  final AppLinks links;

  Future<void> _open(BuildContext context, String url) async {
    var opened = false;
    try {
      opened = await launchExternalUrl(url);
    } catch (_) {
      // Keep the URL available when the platform cannot open a browser.
    }
    if (opened || !context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (context) => EscapeClosesModal(
        child: AlertDialog(
          scrollable: true,
          title: Text(l10n.error),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.externalLinkFailedAdvice),
              const SizedBox(height: 12),
              SelectableText(url),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Clipboard.setData(ClipboardData(text: url)),
              child: Text(l10n.copy),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = LevelTestLocalizations(host, context);
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    return AlertDialog(
      key: const ValueKey('patchedGameDownloadDialog'),
      scrollable: true,
      constraints: const BoxConstraints(maxWidth: 520),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(text.exportPatchedGameDownload),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text.exportPatchedGameBody),
          const SizedBox(height: 24),
          Wrap(
            key: const ValueKey('patchedGameDownloadLinks'),
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('patchedGameDownloadHuggingFace'),
                onPressed: () => _open(context, links.patchedGameHuggingFace),
                icon: const Icon(Icons.open_in_new),
                label: Text(text.exportPatchedGameHuggingFace),
              ),
              if (chinese)
                OutlinedButton.icon(
                  key: const ValueKey('patchedGameDownloadBaidu'),
                  onPressed: () => _open(context, links.patchedGameBaidu),
                  icon: const Icon(Icons.cloud_download_outlined),
                  label: Text(text.exportPatchedGameBaidu),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('patchedGameDownloadClose'),
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}
