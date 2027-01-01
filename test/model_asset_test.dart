import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:roomcraft/core/storage/roomcraft_storage.dart';
import 'package:roomcraft/features/editor/furniture_item.dart';
import 'package:roomcraft/features/editor/model3d.dart';
import 'package:roomcraft/features/editor/model_asset.dart';

String _cubeObj(double size) {
  final h = size / 2;
  final n = -h;

  return '''
v $n $n $n
v $h $n $n
v $h $h $n
v $n $h $n
v $n $n $h
v $h $n $h
v $h $h $h
v $n $h $h
f 1 3 2
f 1 4 3
f 5 6 7
f 5 7 8
f 1 2 6
f 1 6 5
f 2 3 7
f 2 7 6
f 3 4 8
f 3 8 7
f 4 1 5
f 4 5 8
''';
}

String _gridObj(int cells, double size) {
  final b = StringBuffer();
  final step = size / cells;
  final half = size / 2;

  for (var z = 0; z <= cells; z++) {
    for (var x = 0; x <= cells; x++) {
      b.writeln('v ${-half + x * step} 0 ${-half + z * step}');
    }
  }

  final stride = cells + 1;

  for (var z = 0; z < cells; z++) {
    for (var x = 0; x < cells; x++) {
      final a = z * stride + x + 1;
      final c = a + stride;
      b.writeln('f $a ${c + 1} ${a + 1}');
      b.writeln('f $a $c ${c + 1}');
    }
  }

  return b.toString();
}

void main() {
  test('membangun aset dari OBJ dengan ukuran terdeteksi dan jejak 2D', () {
    final raw = parseObj(_cubeObj(100));
    final asset = buildModelAsset(
      raw,
      name: ' Kursi Kayu ',
      maxTriangles: modelQualityMedium,
    );

    expect(asset, isNotNull);
    expect(asset!.name, 'Kursi Kayu');
    expect(asset.widthCm, closeTo(100, 0.1));
    expect(asset.lengthCm, closeTo(100, 0.1));
    expect(asset.heightCm, closeTo(100, 0.1));
    expect(asset.triangleCount, 12);
    expect(asset.model.footprint().length, greaterThanOrEqualTo(3));

    final restored = ModelAsset.fromJson(asset.toJson());

    expect(restored, isNotNull);
    expect(restored!.name, asset.name);
    expect(restored.triangleCount, asset.triangleCount);
    expect(restored.widthCm, closeTo(asset.widthCm, 0.001));
    expect(ModelAsset.decodeList(ModelAsset.encodeList([asset])).length, 1);
  });

  test('detail dibatasi tanpa menghilangkan proporsi model', () {
    final raw = parseObj(_gridObj(12, 80));
    final asset = buildModelAsset(raw, name: 'Panel', maxTriangles: 150);

    expect(asset, isNotNull);
    expect(asset!.triangleCount, lessThan(raw.triangleCount));
    expect(asset.triangleCount, lessThanOrEqualTo(150));

    var min = double.infinity;
    var max = -double.infinity;

    for (final part in asset.model.parts) {
      for (final v in part.vertices) {
        min = min < v ? min : v;
        max = max > v ? max : v;
      }
    }

    expect(min, closeTo(0.0, 0.1));
    expect(max, closeTo(1.0, 0.1));
    expect(asset.model.footprint().length, greaterThanOrEqualTo(3));
  });

  test('furnitur dari aset menyesuaikan ukuran ruangan otomatis', () {
    final raw = parseObj(_cubeObj(300));
    final asset = buildModelAsset(
      raw,
      name: 'Lemari',
      maxTriangles: modelQualityMedium,
    )!;

    final item = itemFromModelAsset(asset, 200, 150);

    expect(item.widthCm, closeTo(150, 0.01));
    expect(item.lengthCm, closeTo(150, 0.01));
    expect(item.heightCm, closeTo(150, 0.01));
    expect(item.customName, 'Lemari');
    expect(item.model, same(asset.model));
    expect(item.customPoints, asset.model.footprint());
    expect(item.shape, FurnitureShape.polygon);
  });

  test('koordinat ekstrem tidak membuat buildModel melempar galat', () {
    const obj = '''
v 1e308 1e308 1e308
v -1e308 -1e308 -1e308
v 0 0 0
f 1 2 3
''';
    final parsed = parseModelData(text: obj);

    expect(parsed.error, isNull);
    expect(
      buildModelAsset(parsed.mesh!, name: 'Ekstrem', maxTriangles: 2500),
      isNull,
    );
  });

  test('model dengan segitiga berlebih ditolak sebelum dialokasikan', () {
    final b = StringBuffer()
      ..writeln('v 0 0 0')
      ..writeln('v 1 0 0')
      ..writeln('v 0 1 0');

    for (var i = 0; i <= parseMaxTriangles; i++) {
      b.writeln('f 1 2 3');
    }

    final obj = parseModelData(text: b.toString());
    expect(obj.error, parseTooComplex);
    expect(obj.mesh, isNull);

    final stl = Uint8List(84 + (parseMaxTriangles + 1) * 50);
    ByteData.sublistView(stl)
        .setUint32(80, parseMaxTriangles + 1, Endian.little);
    final parsedStl = parseModelData(bytes: stl);
    expect(parsedStl.error, parseTooComplex);
    expect(parsedStl.mesh, isNull);
  });

  test('aset tersimpan bisa dimuat ulang dan dihapus', () async {
    final dir = await Directory.systemTemp.createTemp('roomcraft_assets_');
    addTearDown(() async {
      await Hive.box<String>('roomcraft_data').clear();
    });

    Hive.init(dir.path);
    await Hive.openBox<String>('roomcraft_data');

    final raw = parseObj(_cubeObj(50));
    final asset = buildModelAsset(
      raw,
      name: 'Meja',
      maxTriangles: modelQualityLow,
    )!;

    await RoomcraftStorage.saveModelAssets([asset]);
    expect(RoomcraftStorage.loadModelAssets().single.name, 'Meja');

    final renamed = ModelAsset(
      id: asset.id,
      name: 'Meja Baru',
      model: asset.model,
      widthCm: asset.widthCm,
      lengthCm: asset.lengthCm,
      heightCm: asset.heightCm,
    );

    await RoomcraftStorage.saveModelAssets([renamed, asset]);
    expect(RoomcraftStorage.loadModelAssets().length, 2);

    await RoomcraftStorage.saveModelAssets([renamed]);
    expect(RoomcraftStorage.loadModelAssets().single.name, 'Meja Baru');
  });
}
