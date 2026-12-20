import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Show a dialog that prompts the user to confirm a deletion.
///
/// Returns whether it is ok to proceed with deletion.
///
/// When [customDescription] is set it is used instead of confirmDeleteDesc.
Future<bool> showConfirmDeletionDialog(BuildContext context, {
  String? customTitle,
  String? customDescription,
}) async =>
await showDialog<bool>(context: context,
  builder: (context) => AlertDialog(
    title: Text(customTitle ?? AppLocalizations.of(context)!.confirmDelete),
    content: Text(customDescription ?? AppLocalizations.of(context)!.confirmDeleteDesc),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(AppLocalizations.of(context)!.btnCancel),
      ),
      Theme(
        data: ThemeData.from(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.red,
            brightness: Theme.of(context).brightness,
          ),
          useMaterial3: true,
        ),
        child: ElevatedButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.delete_forever),
          label: Text(AppLocalizations.of(context)!.btnConfirm),
        ),
      ),
    ],
  ),
) ?? false;
