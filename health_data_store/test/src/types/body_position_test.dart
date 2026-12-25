import 'package:health_data_store/src/types/body_position.dart';
import 'package:test/test.dart';

void main() {
  test('tryParse parses enum names and common variants', () {
    expect(BodyPosition.tryParse('standing'), BodyPosition.standing);
    expect(BodyPosition.tryParse('STANDING'), BodyPosition.standing);
    expect(BodyPosition.tryParse('sitting'), BodyPosition.sitting);
    expect(BodyPosition.tryParse('lyingDown'), BodyPosition.lyingDown);
    expect(BodyPosition.tryParse('lying_down'), BodyPosition.lyingDown);
    expect(BodyPosition.tryParse('lying down'), BodyPosition.lyingDown);
    expect(BodyPosition.tryParse('  Lying Down  '), BodyPosition.lyingDown);
    expect(BodyPosition.tryParse('reclining'), BodyPosition.reclining);
  });

  test('tryParse returns null for null, empty, or unknown values', () {
    expect(BodyPosition.tryParse(null), isNull);
    expect(BodyPosition.tryParse(''), isNull);
    expect(BodyPosition.tryParse('   '), isNull);
    expect(BodyPosition.tryParse('floating'), isNull);
  });
}
