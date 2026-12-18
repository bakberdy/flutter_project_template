import 'dart:io';
import 'dart:typed_data';

/// An 8-bit RGBA image, one [Uint8List] per row.
final class RgbaImage {
  const RgbaImage(this.width, this.height, this.rows);

  final int width;
  final int height;
  final List<Uint8List> rows;

  /// Whether both images hold the same pixels.
  bool samePixelsAs(RgbaImage other) {
    if (width != other.width || height != other.height) return false;
    for (var y = 0; y < height; y++) {
      final a = rows[y];
      final b = other.rows[y];
      for (var i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return false;
      }
    }
    return true;
  }
}

const _signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

/// Reads an 8-bit RGBA, non-interlaced PNG. Returns null when [path] is
/// missing or is not such a file.
RgbaImage? readPng(String path) {
  final file = File(path);
  if (!file.existsSync()) return null;
  return decodePng(file.readAsBytesSync());
}

RgbaImage? decodePng(Uint8List data) {
  if (data.length < 8) return null;
  for (var i = 0; i < 8; i++) {
    if (data[i] != _signature[i]) return null;
  }
  final view = ByteData.sublistView(data);
  var position = 8;
  var width = 0;
  var height = 0;
  final compressed = BytesBuilder(copy: false);
  while (position + 8 <= data.length) {
    final length = view.getUint32(position);
    final tag = String.fromCharCodes(data, position + 4, position + 8);
    final body = Uint8List.sublistView(
      data,
      position + 8,
      position + 8 + length,
    );
    if (tag == 'IHDR') {
      width = ByteData.sublistView(body).getUint32(0);
      height = ByteData.sublistView(body).getUint32(4);
      final depth = body[8];
      final colorType = body[9];
      final interlace = body[12];
      if (depth != 8 || colorType != 6 || interlace != 0) return null;
    } else if (tag == 'IDAT') {
      compressed.add(body);
    }
    position += 12 + length;
  }

  final Uint8List raw;
  try {
    raw = Uint8List.fromList(zlib.decode(compressed.takeBytes()));
  } on Object {
    return null;
  }
  final stride = width * 4;
  if (raw.length != height * (stride + 1)) return null;

  final rows = <Uint8List>[];
  var previous = Uint8List(stride);
  for (var y = 0; y < height; y++) {
    final filter = raw[y * (stride + 1)];
    final line = Uint8List.fromList(
      raw.sublist(y * (stride + 1) + 1, (y + 1) * (stride + 1)),
    );
    for (var i = 0; i < stride; i++) {
      final a = i >= 4 ? line[i - 4] : 0;
      final b = previous[i];
      final c = i >= 4 ? previous[i - 4] : 0;
      switch (filter) {
        case 1:
          line[i] = (line[i] + a) & 255;
        case 2:
          line[i] = (line[i] + b) & 255;
        case 3:
          line[i] = (line[i] + (a + b) ~/ 2) & 255;
        case 4:
          final p = a + b - c;
          final pa = (p - a).abs();
          final pb = (p - b).abs();
          final pc = (p - c).abs();
          final predictor = pa <= pb && pa <= pc ? a : (pb <= pc ? b : c);
          line[i] = (line[i] + predictor) & 255;
        case 0:
          break;
        default:
          return null;
      }
    }
    rows.add(line);
    previous = line;
  }
  return RgbaImage(width, height, rows);
}

/// Encodes [image] as an 8-bit RGBA PNG without row filtering.
Uint8List encodePng(RgbaImage image) {
  final raw = BytesBuilder(copy: false);
  for (final row in image.rows) {
    raw
      ..addByte(0)
      ..add(row);
  }
  final header = ByteData(13)
    ..setUint32(0, image.width)
    ..setUint32(4, image.height)
    ..setUint8(8, 8)
    ..setUint8(9, 6);
  final out = BytesBuilder(copy: false)
    ..add(_signature)
    ..add(_chunk('IHDR', header.buffer.asUint8List()))
    ..add(
      _chunk(
        'IDAT',
        Uint8List.fromList(
          ZLibEncoder(level: 9).convert(raw.takeBytes()),
        ),
      ),
    )
    ..add(_chunk('IEND', Uint8List(0)));
  return out.takeBytes();
}

Uint8List _chunk(String tag, Uint8List body) {
  final tagBytes = Uint8List.fromList(tag.codeUnits);
  final crcInput = Uint8List(tagBytes.length + body.length)
    ..setAll(0, tagBytes)
    ..setAll(tagBytes.length, body);
  final out = ByteData(12 + body.length)..setUint32(0, body.length);
  final bytes = out.buffer.asUint8List()
    ..setAll(4, tagBytes)
    ..setAll(8, body);
  out.setUint32(8 + body.length, _crc32(crcInput));
  return bytes;
}

final List<int> _crcTable = List.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(Uint8List data) {
  var c = 0xFFFFFFFF;
  for (final byte in data) {
    c = _crcTable[(c ^ byte) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

/// Box filter by an integer ratio; exact for the ratios used here.
RgbaImage resizeBox(RgbaImage image, int size) {
  final k = image.width ~/ size;
  final rows = <Uint8List>[];
  for (var oy = 0; oy < size; oy++) {
    final line = Uint8List(size * 4);
    for (var ox = 0; ox < size; ox++) {
      final acc = [0, 0, 0, 0];
      for (var dy = 0; dy < k; dy++) {
        final row = image.rows[oy * k + dy];
        for (var dx = 0; dx < k; dx++) {
          final i = (ox * k + dx) * 4;
          for (var c = 0; c < 4; c++) {
            acc[c] += row[i + c];
          }
        }
      }
      for (var c = 0; c < 4; c++) {
        line[ox * 4 + c] = acc[c] ~/ (k * k);
      }
    }
    rows.add(line);
  }
  return RgbaImage(size, size, rows);
}

/// Rounds the corners (radius [radiusPercent] of the side) by scaling the
/// alpha channel with a [supersampling] x [supersampling] coverage grid.
RgbaImage roundCorners(
  RgbaImage image, {
  double radiusPercent = 22,
  int supersampling = 4,
}) {
  final size = image.width;
  final r = size * radiusPercent / 100;
  final rows = <Uint8List>[];
  for (var y = 0; y < size; y++) {
    final line = Uint8List.fromList(image.rows[y]);
    for (var x = 0; x < size; x++) {
      var hit = 0;
      for (var sy = 0; sy < supersampling; sy++) {
        for (var sx = 0; sx < supersampling; sx++) {
          final px = x + (sx + .5) / supersampling;
          final py = y + (sy + .5) / supersampling;
          final cx = px.clamp(r, size - r);
          final cy = py.clamp(r, size - r);
          if ((px - cx) * (px - cx) + (py - cy) * (py - cy) <= r * r) hit++;
        }
      }
      final i = x * 4 + 3;
      line[i] = line[i] * hit ~/ (supersampling * supersampling);
    }
    rows.add(line);
  }
  return RgbaImage(size, size, rows);
}
