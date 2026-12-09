import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roomcraft/features/editor/furniture_item.dart';
import 'package:roomcraft/features/editor/furniture_material.dart';
import 'package:roomcraft/features/editor/furniture_style.dart';

void main() {
  test('semua tipe furnitur punya ukuran bawaan positif', () {
    for (final type in FurnitureType.values) {
      expect(type.defaultWidthCm, greaterThan(0), reason: type.name);
      expect(type.defaultLengthCm, greaterThan(0), reason: type.name);
      expect(type.defaultHeightCm, greaterThan(0), reason: type.name);
    }
  });

  test('warna kustom tersimpan dan menang atas warna bahan', () {
    const item = FurnitureItem(
      id: 'a',
      type: FurnitureType.bookshelf,
      xCm: 0,
      yCm: 0,
      widthCm: 90,
      lengthCm: 35,
      colorValue: 0xFF3366CC,
    );

    expect(item.paintColor, const Color(0xFF3366CC));

    final restored = FurnitureItem.fromJson(item.toJson());

    expect(restored.colorValue, 0xFF3366CC);
    expect(restored.paintColor, item.paintColor);

    const plain = FurnitureItem(
      id: 'a',
      type: FurnitureType.bookshelf,
      xCm: 0,
      yCm: 0,
      widthCm: 90,
      lengthCm: 35,
    );

    expect(
      plain.copyWith(clearColorValue: true).paintColor,
      plain.material.color,
    );
  });

  test('elevasi tersimpan lewat JSON', () {
    const item = FurnitureItem(
      id: 'e',
      type: FurnitureType.rug,
      xCm: 1,
      yCm: 2,
      widthCm: 100,
      lengthCm: 50,
      elevationCm: 30,
    );
    final restored = FurnitureItem.fromJson(item.toJson());
    expect(restored.elevationCm, 30);
  });

  test('aturan tumpang tindih per tipe', () {
    expect(FurnitureType.rug.allowsFloorOverlap, isTrue);
    expect(FurnitureType.plant.allowsFloorOverlap, isTrue);
    expect(FurnitureType.bed.allowsFloorOverlap, isFalse);
  });
}
