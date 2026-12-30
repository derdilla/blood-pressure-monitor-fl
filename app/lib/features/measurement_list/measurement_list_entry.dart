import 'package:blood_pressure_app/components/confirm_deletion_dialog.dart';
import 'package:blood_pressure_app/components/nullable_text.dart';
import 'package:blood_pressure_app/components/pressure_text.dart';
import 'package:blood_pressure_app/data_util/entry_context.dart';
import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:blood_pressure_app/model/blood_pressure/body_position_extension.dart';
import 'package:blood_pressure_app/model/blood_pressure/measurement_location_extension.dart';
import 'package:blood_pressure_app/model/blood_pressure/pressure_unit.dart';
import 'package:blood_pressure_app/model/combined_entry.dart';
import 'package:blood_pressure_app/model/storage/storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_data_store/health_data_store.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Display of a blood pressure measurement data.
class MeasurementListRow extends StatelessWidget {
  /// Create a display of a measurements.
  const MeasurementListRow({super.key,
    required this.data,
    required this.onRequestEdit,
  });

  /// The measurement to display.
  final CombinedEntry data;

  /// Called when the user taps on the edit icon.
  final void Function() onRequestEdit; // TODO: consider removing in favor of context methods

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final settings = context.watch<Settings>();
    final formatter = DateFormat(settings.dateFormatString);
    final intake = data.intake;
    
    Color? color = data.color == null ? null : Color(data.color!);
    if (color == null) {
      final sys = data.sys?.inUnit(settings.preferredPressureUnit) ?? -1;
      final dia = data.dia?.inUnit(settings.preferredPressureUnit) ?? -1;
      if (sys > settings.sysWarn || dia > settings.diaWarn) {
        color = Colors.redAccent.shade400;
      }
    }

    return ExpansionTile(
      // Leading color possible
      title: DefaultTextStyle(
        style: (settings.bigText ? textTheme.titleLarge : textTheme.titleMedium) ?? TextStyle(),
        child: _buildRow(formatter),
      ),
      childrenPadding: const EdgeInsets.only(bottom: 10),
      backgroundColor: color?.withAlpha(30),
      collapsedShape: color == null ? null : Border(
        left: BorderSide(color: color, width: 8),
      ),
      children: [
        ListTile(
          subtitle: Text(formatter.format(data.time)),
          title: Text(localizations.timestamp),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onRequestEdit,
                icon: const Icon(Icons.edit),
                tooltip: localizations.edit,
              ),
              IconButton(
                onPressed: () => context.deleteEntry(data),
                icon: const Icon(Icons.delete),
                tooltip: localizations.delete,
              ),
            ],
          ),
        ),
        if (data.bodyPosition != null)
          ListTile(
            title: Text(localizations.bodyPosition),
            subtitle: Text(data.bodyPosition!.localize(localizations)),
          ),
        if (data.measurementLocation != null)
          ListTile(
            title: Text(localizations.measurementLocation),
            subtitle: Text(data.measurementLocation!.localize(localizations)),
          ),
        if (data.note?.note?.isNotEmpty ?? false)
          ListTile(
            title: Text(localizations.note),
            subtitle: Text(data.note!.note!),
          ),
        if (intake != null)
          ListTile(
            title: Text(intake.medicine.designation),
            subtitle: Text('${intake.dosis.mg}mg'), // TODO: setting for unit
            leading: Icon(Icons.medication,
              color: intake.medicine.color == null ? null : Color(intake.medicine.color!)),
            trailing: IconButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final intakeRepo = RepositoryProvider.of<MedicineIntakeRepository>(context);
                if (!settings.confirmDeletion || await showConfirmDeletionDialog(context)) {
                  await intakeRepo.remove(intake);
                }
                messenger.removeCurrentSnackBar();
                messenger.showSnackBar(SnackBar(
                  content: Text(localizations.deletionConfirmed),
                  action: SnackBarAction(
                    label: localizations.btnUndo,
                    onPressed: () => intakeRepo.add(intake),
                  ),
                ));
              },
              icon: const Icon(Icons.delete),
            ),
          ),
      ],
    );
  }

  Row _buildRow(DateFormat formatter) => Row(
    children: [
      Expanded(
        flex: 30,
        child: PressureText(data.sys),
      ),
      Expanded(
        flex: 30,
        child: PressureText(data.dia),
      ),
      Expanded(
        flex: 30,
        child: NullableText((data.pul?.toString())),
      ),
      Expanded(
        flex: 10,
        child: data.intake != null ? Icon(Icons.medication) : SizedBox.shrink(),
      ),
    ],
  );
}
