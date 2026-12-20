import 'package:blood_pressure_app/l10n/app_localizations.dart';

/// Different modes for the bluetooth input field.
enum BluetoothInputMode {
  /// No bluetooth input.
  disabled,
  /// The new bluetooth input with bluetooth_low_energy backend.
  enabled;

  /// Create a [BluetoothInputMode.deserialize]able number.
  int get serialized => switch(this) {
    BluetoothInputMode.disabled => 0,
    BluetoothInputMode.enabled => 3,
  };

  /// Try to create an object from [serialized] form.
  static BluetoothInputMode? deserialize(int? value) => switch (value) {
    0 => BluetoothInputMode.disabled,
    1 || 2 || 3 => BluetoothInputMode.enabled,
    _ => null,
  };

  /// Determine the matching localization.
  String localize(AppLocalizations localizations) => switch(this) {
    BluetoothInputMode.disabled => localizations.disabled,
    BluetoothInputMode.enabled => localizations.stableBluetoothInput,
  };
}
