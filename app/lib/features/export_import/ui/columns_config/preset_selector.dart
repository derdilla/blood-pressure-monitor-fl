import 'package:blood_pressure_app/features/export_import/model/export_preset.dart';
import 'package:blood_pressure_app/features/settings/tiles/dropdown_list_tile.dart';
import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:blood_pressure_app/model/storage/storage.dart';
import 'package:blood_pressure_app/model/storage/types/export_format_setting.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PresetSelector extends StatelessWidget {
  const PresetSelector({super.key});

  @override
  Widget build(BuildContext context) => DropDownListTile<String>(
    title: Text(AppLocalizations.of(context)!.exportFieldsPreset),
    value: getPreset(context),
    items: [
      for (final preset in context.watch<ExportSettings>().allPresets)
        DropdownMenuItem(
          value: preset.id,
          child: Text(preset.localize(AppLocalizations.of(context)!)),
        ),
    ],
    onChanged: (selectedPreset) {
      if (selectedPreset == null) return;
      setPreset(context, selectedPreset);
    },
  );

  String? getPreset(BuildContext context) => switch(context.watch<ExportSettings>().exportFormat) {
    ExportFormat.csv => context.watch<CsvExportSettings>().activePreset,
    ExportFormat.xls => context.watch<ExcelExportSettings>().activePreset,
    ExportFormat.pdf => context.watch<PdfExportSettings>().activePreset,
    ExportFormat.db => null,
  };

  void setPreset(BuildContext context, String presetId) => switch(context.read<ExportSettings>().exportFormat) {
    ExportFormat.csv => context.read<CsvExportSettings>().activePreset = presetId,
    ExportFormat.xls => context.read<ExcelExportSettings>().activePreset = presetId,
    ExportFormat.pdf => context.read<PdfExportSettings>().activePreset = presetId,
    ExportFormat.db => null,
  };
}
