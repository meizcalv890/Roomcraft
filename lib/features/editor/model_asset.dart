import 'dart:convert';
import 'dart:math' as math;

import '../../core/utils/id_generator.dart';
import 'furniture_item.dart';
import 'model3d.dart';

/// Aset 3D tersimpan yang bisa dipakai berulang kali di banyak proyek.
class ModelAsset {
  const ModelAsset({
    required this.id,
    required this.name,
    required this.model,
    required this.widthCm,
    required this.lengthCm,
    required this.heightCm,
  });

  final String id;
  final String name;
  final FurnitureModel model;

  /// Ukuran fisik asli (cm) yang terdeteksi dari berkas.
  final double widthCm;
  final double lengthCm;
  final double heightCm;

  int get triangleCount => model.triangleCount;

  /// Perkiraan ukuran penyimpanan teks model (KB).
  double get sizeKb => utf8.encode(jsonEncode(model.toJson())).length / 1024.0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'widthCm': widthCm,
    'lengthCm': lengthCm,
    'heightCm': heightCm,
    'model': model.toJson(),
  };

  static ModelAsset? fromJson(Object? raw) {
    if (raw is! Map) return null;

    final model = FurnitureModel.fromJson(raw['model']);
    final id = raw['id'];
    final name = raw['name'];
    final w = raw['widthCm'];
    final d = raw['lengthCm'];
    final h = raw['heightCm'];

    if (model == null ||
        id is! String ||
        id.isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        w is! num ||
        d is! num ||
        h is! num) {
      return null;
    }

    return ModelAsset(
      id: id,
      name: name.trim(),
      model: model,
      widthCm: w.toDouble().clamp(1.0, 100000.0),
      lengthCm: d.toDouble().clamp(1.0, 100000.0),
      heightCm: h.toDouble().clamp(1.0, 100000.0),
    );
  }

  static List<ModelAsset> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! List) return const [];

      final assets = <ModelAsset>[];

      for (final e in decoded) {
        final asset = ModelAsset.fromJson(e);
        if (asset != null) assets.add(asset);
      }

      return assets;
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<ModelAsset> assets) =>
      jsonEncode([for (final a in assets) a.toJson()]);
}

/// Batas segitiga tiap tingkat detail. Model disederhanakan sampai batas ini
/// tanpa mengubah proporsi dan jejak luarnya.
const int modelQualityLow = 2500;
const int modelQualityMedium = 6000;
const int modelQualityHigh = 12000;

double _guessUnitToCm(RawMesh raw) {
  var minV = double.infinity;
  var maxV = -double.infinity;

  for (final v in raw.vertices) {
    minV = math.min(minV, v);
    maxV = math.max(maxV, v);
  }

  final extent = maxV - minV;

  if (extent < 10) return 100; // m
  if (extent <= 300) return 1; // cm

  return 0.1; // mm
}

/// Membangun aset teroptimasi dari jaring mentah, lengkap dengan ukuran
/// fisik yang terdeteksi otomatis dari satuan berkas.
ModelAsset? buildModelAsset(
  RawMesh raw, {
  required String name,
  required int maxTriangles,
  bool zUp = false,
}) {
  final built = buildModel(
    raw,
    zUp: zUp,
    quarterTurns: 0,
    maxTriangles: maxTriangles,
  );

  if (built == null) return null;

  final f = _guessUnitToCm(raw);

  return ModelAsset(
    id: IdGenerator.next(),
    name: name.trim().isEmpty ? '3D model' : name.trim(),
    model: built.model,
    widthCm: math.max(1.0, built.sizeX * f),
    lengthCm: math.max(1.0, built.sizeZ * f),
    heightCm: math.max(1.0, built.sizeY * f),
  );
}

/// Membuat furnitur dari aset tersimpan. Ukuran dan jejak 2D mengikuti
/// model otomatis, diperkecil proporsional bila melebihi ruangan.
FurnitureItem itemFromModelAsset(
  ModelAsset asset,
  double roomWidthCm,
  double roomLengthCm,
) {
  final f = math.min(
    1.0,
    math.min(roomWidthCm / asset.widthCm, roomLengthCm / asset.lengthCm),
  );

  final hull = asset.model.footprint();

  return FurnitureItem(
    id: IdGenerator.next(),
    type: FurnitureType.custom,
    xCm: 0,
    yCm: 0,
    widthCm: math.max(1.0, asset.widthCm * f),
    lengthCm: math.max(1.0, asset.lengthCm * f),
    heightCm: math.max(1.0, asset.heightCm * f),
    shape: hull.length >= 3 ? FurnitureShape.polygon : FurnitureShape.rectangle,
    customPoints: hull,
    customName: asset.name,
    model: asset.model,
  );
}
