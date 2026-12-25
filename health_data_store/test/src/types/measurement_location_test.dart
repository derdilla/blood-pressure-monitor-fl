import 'package:health_data_store/src/types/measurement_location.dart';
import 'package:test/test.dart';

void main() {
  test('tryParse parses enum names and common variants', () {
    expect(MeasurementLocation.tryParse('leftWrist'),
        MeasurementLocation.leftWrist);
    expect(MeasurementLocation.tryParse('left_wrist'),
        MeasurementLocation.leftWrist);
    expect(MeasurementLocation.tryParse('left wrist'),
        MeasurementLocation.leftWrist);
    expect(MeasurementLocation.tryParse('rightWrist'),
        MeasurementLocation.rightWrist);
    expect(MeasurementLocation.tryParse('right_wrist'),
        MeasurementLocation.rightWrist);
    expect(MeasurementLocation.tryParse('right wrist'),
        MeasurementLocation.rightWrist);
    expect(MeasurementLocation.tryParse('leftUpperArm'),
        MeasurementLocation.leftUpperArm);
    expect(MeasurementLocation.tryParse('left_upper_arm'),
        MeasurementLocation.leftUpperArm);
    expect(MeasurementLocation.tryParse('left upper arm'),
        MeasurementLocation.leftUpperArm);
    expect(MeasurementLocation.tryParse('rightUpperArm'),
        MeasurementLocation.rightUpperArm);
    expect(MeasurementLocation.tryParse('right_upper_arm'),
        MeasurementLocation.rightUpperArm);
    expect(MeasurementLocation.tryParse('RIGHT UPPER ARM'),
        MeasurementLocation.rightUpperArm);
  });

  test('tryParse returns null for null, empty, or unknown values', () {
    expect(MeasurementLocation.tryParse(null), isNull);
    expect(MeasurementLocation.tryParse(''), isNull);
    expect(MeasurementLocation.tryParse('   '), isNull);
    expect(MeasurementLocation.tryParse('ankle'), isNull);
  });
}
