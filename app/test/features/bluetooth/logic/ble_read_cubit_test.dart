import 'package:blood_pressure_app/features/bluetooth/logic/ble_read_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects devices that send big endian measurements', () {
    expect(BleReadCubit.isKnownBigEndianDevice('Beurer BM85'), true);
    expect(BleReadCubit.isKnownBigEndianDevice('BM59'), false);
    expect(BleReadCubit.isKnownBigEndianDevice('Elite 900'), false);
    expect(BleReadCubit.isKnownBigEndianDevice('Beurer BM96'), false);
    expect(BleReadCubit.isKnownBigEndianDevice(null), false);
  });

  // TODO: test once practice shows there are no flaws in these goals:
  // - success path works
  // - should fail when device not connected
  // - should fail without matching service
  // - fails without matching characteristic
  // - fails when not able to read data
}
