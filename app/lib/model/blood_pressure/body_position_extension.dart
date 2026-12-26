import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:health_data_store/health_data_store.dart';

/// Localization helper for [BodyPosition].
extension BodyPositionLocalization on BodyPosition {
  /// Returns the localized label for this [BodyPosition].
  String localize(AppLocalizations localizations) => switch (this) {
    BodyPosition.standing => localizations.bodyPositionStanding,
    BodyPosition.sitting => localizations.bodyPositionSitting,
    BodyPosition.lyingDown => localizations.bodyPositionLyingDown,
    BodyPosition.reclining => localizations.bodyPositionReclining,
  };
}
