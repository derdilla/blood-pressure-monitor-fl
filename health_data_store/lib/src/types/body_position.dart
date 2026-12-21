/// Body position in which a blood pressure measurement was taken.
enum BodyPosition {
  /// Standing upright.
  standing,

  /// Sitting down.
  sitting,

  /// Lying flat (supine).
  lyingDown,

  /// Semi-recumbent / reclining.
  reclining;

  /// Parses a string into a [BodyPosition], returning `null` if unknown.
  ///
  /// Matches enum names case-insensitively as well as snake_case and
  /// space-separated variants (e.g., `lying_down`, `lying down`).
  static BodyPosition? tryParse(String? value) {
    if (value == null) return null;
    final normalized =
        value.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
    if (normalized.isEmpty) return null;
    return switch (normalized) {
      'standing' => BodyPosition.standing,
      'sitting' => BodyPosition.sitting,
      'lyingdown' => BodyPosition.lyingDown,
      'reclining' => BodyPosition.reclining,
      _ => null,
    };
  }
}
