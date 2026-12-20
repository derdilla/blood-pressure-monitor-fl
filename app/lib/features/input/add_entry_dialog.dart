import 'dart:async';

import 'package:blood_pressure_app/components/confirm_deletion_dialog.dart';
import 'package:blood_pressure_app/components/fullscreen_dialog.dart';
import 'package:blood_pressure_app/features/input/forms/add_multiple_entries_form.dart';
import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:blood_pressure_app/logging.dart';
import 'package:blood_pressure_app/model/combined_entry.dart';
import 'package:blood_pressure_app/model/storage/storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Input mask for entering measurements.
class AddEntryDialog extends StatefulWidget {
  /// Create a input mask for entering measurements.
  /// 
  /// This is usually created through the [showAddEntryDialog] function.
  const AddEntryDialog({super.key,
    this.initialRecord,
  });

  /// Values that are prefilled.
  ///
  /// When this is null the timestamp is [DateTime.now] and the other fields
  /// will be empty.
  final CombinedEntry? initialRecord;

  @override
  State<AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<AddEntryDialog> with TypeLogger {
  final formKey = GlobalKey<AddMultipleEntriesFormState>();

  void _onSavePressed() {
    if (formKey.currentState?.validate() ?? false) {
      final result = formKey.currentState?.save();
      logger.finer('Returning result: $result');
      Navigator.pop(context, result);
    } else {
      // Errors are displayed below their specific widgets
    }
  }

  Future<bool> shouldPop() async {
    if (context.read<Settings>().validateInputs
        && !(formKey.currentState?.isEmpty ?? true)) {
      final res = await showConfirmDeletionDialog(context,
        customTitle: AppLocalizations.of(context)!.discardData,
        customDescription: AppLocalizations.of(context)!.warnDiscardingData,
      );
      return res;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    // Popping though system buttons
    onPopInvokedWithResult: (didPop, result) async {
      if(didPop) return;
      if (await shouldPop() && context.mounted) Navigator.pop(context, result);
    },
    child: FullscreenDialog(
      actionButtonText: AppLocalizations.of(context)!.btnSave,
      onActionButtonPressed: _onSavePressed,
      // Popping though in-app buttons
      canClose: shouldPop,
      bottomAppBar: context.select((Settings s) => s.bottomAppBars),
      body: AddMultipleEntriesForm(
        key: formKey,
        initialValue: widget.initialRecord == null ? null : [widget.initialRecord!],
      ),
    ),
  );
}

/// Shows a dialog to input a blood pressure measurement or a medication.
Future<List<CombinedEntry>?> showAddEntryDialog(
  BuildContext context,
  [CombinedEntry? initialRecord,
]) async {
  if (context.mounted) {
    return showDialog<List<CombinedEntry>>(
      context: context, builder: (context) =>
        AddEntryDialog(
          initialRecord: initialRecord,
        ),
    );
  }
  return null;
}
