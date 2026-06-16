// Draws the Wavelength launcher icon — the "Resonance" mark: concentric white
// rings on a diagonal blue gradient. Run with:
//
//   dart run tool/generate_icon.dart
//   dart run flutter_launcher_icons
//
// Emits three 1024×1024 PNGs into assets/icon/:
//   * wavelength_icon.png     — gradient + rings (legacy / iOS / image_path)
//   * wavelength_icon_bg.png  — gradient only    (adaptive background)
//   * wavelength_icon_fg.png  — rings, transparent (adaptive foreground)
//
// Rings stay inside the adaptive "safe zone" (~60% of the canvas) so launcher
// masks never clip them. Rendered at 2× and downscaled for anti-aliasing.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main() {
  const out = 1024; // final size
  const ss = 2; // supersampling factor
  const size = out * ss;
  const center = size / 2;
  const scale = size / 1024.0; // ring geometry is authored in 1024 units

  // Brand blues (top-left → bottom-right).
  const c1 = [0x60, 0xA5, 0xFA];
  const c2 = [0x25, 0x63, 0xEB];

  int lerp(int a, int b, double t) => (a + (b - a) * t).round();
  bool isRing(double d) {
    final db = d / scale; // back to 1024 units
    return db <= 84 || (db >= 151 && db <= 201) || (db >= 248 && db <= 288);
  }

  final combined = img.Image(width: size, height: size, numChannels: 4);
  final background = img.Image(width: size, height: size, numChannels: 4);
  final foreground = img.Image(width: size, height: size, numChannels: 4);

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final t = ((x + y) / (2 * size)).clamp(0.0, 1.0);
      final gr = lerp(c1[0], c2[0], t);
      final gg = lerp(c1[1], c2[1], t);
      final gb = lerp(c1[2], c2[2], t);
      final d = math
          .sqrt(math.pow(x - center, 2) + math.pow(y - center, 2))
          .toDouble();
      final ink = isRing(d);

      background.setPixelRgba(x, y, gr, gg, gb, 255);
      if (ink) {
        combined.setPixelRgba(x, y, 255, 255, 255, 255);
        foreground.setPixelRgba(x, y, 255, 255, 255, 255);
      } else {
        combined.setPixelRgba(x, y, gr, gg, gb, 255);
        foreground.setPixelRgba(x, y, 0, 0, 0, 0);
      }
    }
  }

  Directory('assets/icon').createSync(recursive: true);
  void save(String name, img.Image image) {
    final resized = img.copyResize(
      image,
      width: out,
      height: out,
      interpolation: img.Interpolation.average,
    );
    File('assets/icon/$name').writeAsBytesSync(img.encodePng(resized));
    stdout.writeln('wrote assets/icon/$name');
  }

  save('wavelength_icon.png', combined);
  save('wavelength_icon_bg.png', background);
  save('wavelength_icon_fg.png', foreground);
}
