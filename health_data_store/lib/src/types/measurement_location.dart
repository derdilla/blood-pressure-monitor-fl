/// Body location where a blood pressure measurement was taken.
enum MeasurementLocation {
  /// Left wrist.
  leftWrist,

  /// Right wrist.
  rightWrist,

  /// Left upper arm.
  leftUpperArm,

  /// Right upper arm.
  rightUpperArm;

  /// Parses a string into a [MeasurementLocation], returning `null` if unknown.
  ///
  /// Matches enum names case-insensitively as well as snake_case and
  /// space-separated variants (e.g., `left_upper_arm`, `left upper arm`).
  static MeasurementLocation? tryParse(String? value) {
    if (value == null) return null;
    final normalized =
        value.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
    if (normalized.isEmpty) return null;
    return switch (normalized) {
      'leftwrist' => MeasurementLocation.leftWrist,
      'rightwrist' => MeasurementLocation.rightWrist,
      'leftupperarm' => MeasurementLocation.leftUpperArm,
      'rightupperarm' => MeasurementLocation.rightUpperArm,
      _ => null,
    };
  }
}
