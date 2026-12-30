import 'dart:math' as math;

import 'package:PiliPlus/utils/volume_boost.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('wheel snaps in the scroll direction and respects boost limits', () {
    final step = VolumeBoost.wheelVolume;
    expect(step(0.32, -120, 1), 0.35);
    expect(step(0.32, 120, 1), 0.30);
    expect(step(0.35, -1, 1), 0.40);
    expect(step(0, 1, 1), 0);
    expect(step(1, -1, 1), 1);
    expect(step(1, -1, 2), 1.05);
  });

  group('VolumeBoost.desktopVolumeToMpvVolume', () {
    test('keeps silence at zero', () {
      expect(VolumeBoost.desktopVolumeToMpvVolume(0), 0);
      expect(VolumeBoost.desktopVolumeToMpvVolume(-0.5), 0);
    });

    test('keeps 100% at mpv volume 100 (0 dB)', () {
      expect(VolumeBoost.desktopVolumeToMpvVolume(1), 100);
      expect(VolumeBoost.desktopVolumeToMpvVolume(1.5), 100);
    });

    test('50% lands on the -30 dB gain midpoint', () {
      // mpv gain = (volume / 100)^3 = 10^(-30 / 20)
      expect(
        VolumeBoost.desktopVolumeToMpvVolume(0.5),
        closeTo(100 * math.pow(10, -0.5), 1e-9),
      );
    });

    test('every 10% adds the same 6 dB of gain', () {
      // 相邻 10% 的 mpv volume 比值恒定 = 10^(6 / 60)
      final expectedRatio = math.pow(10, 0.1).toDouble();
      double? previous;
      for (var step = 1; step <= 10; step++) {
        final current = VolumeBoost.desktopVolumeToMpvVolume(step / 10);
        if (previous != null) {
          expect(current / previous, closeTo(expectedRatio, 1e-9));
        }
        previous = current;
      }
    });
  });
}
