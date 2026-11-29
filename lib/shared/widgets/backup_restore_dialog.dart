import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/theme/app_colors.dart';

/// Copies a full JSON snapshot of rewards, Pookie life stage, streaks,
/// quests, and settings to the system clipboard so progress survives uninstall.
Future<void> copyProgressBackup(BuildContext context, AppDatabase db) async {
  final json = await db.exportProgressBackupJson();
  await Clipboard.setData(ClipboardData(text: json));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Backup copied! Paste & save it in Notes/WhatsApp before uninstalling.',
      ),
    ),
  );
}

/// Prompts the user to paste a previously copied No Doom backup JSON and
/// restores all rewards, streaks, quests, and settings.
Future<bool> showRestoreBackupDialog(
  BuildContext context,
  AppDatabase db,
) async {
  final controller = TextEditingController();
  final c = context.colors;

  final restored = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Restore Progress Backup'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Paste your saved No Doom backup code to restore streaks, Pookie life stage, quests, and settings.',
            style: Theme.of(ctx).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: '{"version":1,...}',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: c.surface,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () async {
                final data = await Clipboard.getData(Clipboard.kTextPlain);
                if (data?.text != null) {
                  controller.text = data!.text!;
                }
              },
              icon: const Icon(Icons.paste_rounded, size: 16),
              label: const Text('Paste from Clipboard'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            final ok = await db.importProgressBackupJson(controller.text);
            if (!ctx.mounted) return;
            Navigator.pop(ctx, ok);
          },
          child: const Text('Restore'),
        ),
      ],
    ),
  );

  controller.dispose();

  if (context.mounted && restored != null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          restored
              ? 'Progress & rewards restored!'
              : 'Invalid backup code. Please check and try again.',
        ),
      ),
    );
  }
  return restored == true;
}
