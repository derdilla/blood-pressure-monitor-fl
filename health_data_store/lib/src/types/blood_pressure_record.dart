import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:health_data_store/src/types/body_position.dart';
import 'package:health_data_store/src/types/measurement_location.dart';
import 'package:health_data_store/src/types/units/pressure.dart';

part 'blood_pressure_record.freezed.dart';

/// Immutable representation of a blood pressure measurement.
@freezed
abstract class BloodPressureRecord with _$BloodPressureRecord {
  /// Create a immutable representation of a blood pressure measurement.
  const factory BloodPressureRecord({
    /// Timestamp when the measurement was taken.
    required DateTime time,

    /// Systolic value of the measurement.
    Pressure? sys,

    /// Diastolic value of the measurement.
    Pressure? dia,

    /// Pulse value of the measurement in bpm.
    int? pul,

    /// Body position when the measurement was taken.
    BodyPosition? bodyPosition,

    /// Body location where the measurement was taken.
    MeasurementLocation? measurementLocation,
  }) = _BloodPressureRecord;
}
