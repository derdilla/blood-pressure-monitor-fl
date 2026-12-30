import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:health_data_store/health_data_store.dart';

/// Localization helper for [MeasurementLocation].
extension MeasurementLocationLocalization on MeasurementLocation {
  /// Returns the localized label for this [MeasurementLocation].
  String localize(AppLocalizations localizations) => switch (this) {
    MeasurementLocation.leftWrist => localizations.measurementLocationLeftWrist,
    MeasurementLocation.rightWrist => localizations.measurementLocationRightWrist,
    MeasurementLocation.leftUpperArm => localizations.measurementLocationLeftUpperArm,
    MeasurementLocation.rightUpperArm => localizations.measurementLocationRightUpperArm,
  };
}
