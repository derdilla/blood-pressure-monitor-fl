import 'dart:convert';

import 'package:blood_pressure_app/features/export_import/model/export_preset.dart';
import 'package:blood_pressure_app/model/storage/types/export_format_setting.dart';
import 'package:blood_pressure_app/model/storage/types/export_preset_list_setting.dart';
import 'package:blood_pressure_app/model/storage/types/string_list_setting.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_annotation/settings_annotation.dart';

part 'export_settings.store.dart';

/// General settings for exporting measurements that are applicable to all export formats.
@GenerateSettings()
class _ExportSettingsSpec extends ChangeNotifier {
  final Setting<ExportFormat> exportFormat = ExportFormatSetting(initialValue: ExportFormat.csv);
  final defaultExportDir = Setting<String>(initialValue: '');
  final exportAfterEveryEntry = Setting<bool>(initialValue: false);
  final addTimestamp = Setting<bool>(initialValue: true);
  /// Presets defined by the user.
  final Setting<List<ExportPreset>> presets = ExportPresetListSetting();
  final Setting<List<String>> customPresetColumns = StringListSetting(initialValue: []);
}
