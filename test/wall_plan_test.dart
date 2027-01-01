import 'package:flutter_test/flutter_test.dart';
import 'package:roomcraft/features/editor/furniture_item.dart';
import 'package:roomcraft/features/editor/room_path.dart';
import 'package:roomcraft/features/editor/wall_plan.dart';

void main() {
  final path = RoomPath.rectangle(400, 300);

  // Lemari gantung 80 cm lebar, tinggi 60 cm, dalam 35 cm, mulai x=100,
  // alas 140 cm dari lantai.
  const cabinet = FurnitureItem(
    id: 'c1',
    type: FurnitureType.custom,
    xCm: 100,
    yCm: 0,
    widthCm: 80,
    lengthCm: 60,
    heightCm: 35,
    elevationCm: 140,
    wallEdgeIndex: 0,
  );

  test('objek dinding menjadi jejak di denah pada sisi yang tertaut', () {
    final prints = buildWallFootprints(path: path, items: const [cabinet]);

    expect(prints.length, 1);
    expect(isWallFootprintId(prints.first.item.id), isTrue);
    expect(wallItemIdFromFootprint(prints.first.item.id), 'c1');
    expect(prints.first.item.xCm, closeTo(100, 0.01));
    expect(prints.first.item.widthCm, closeTo(80, 0.01));
    expect(prints.first.item.yCm, closeTo(0, 0.01));
    expect(prints.first.item.lengthCm, closeTo(35, 0.01));
    expect(prints.first.bottomCm, closeTo(140, 0.01));
    expect(prints.first.topCm, closeTo(200, 0.01));
  });

  test('furnitur lantai tidak ikut menjadi jejak dinding', () {
    final floor = cabinet.copyWith(clearWallEdgeIndex: true);

    expect(floor.isWallFurniture, isFalse);
    expect(buildWallFootprints(path: path, items: [floor]), isEmpty);
  });

  test('sisi di luar jangkauan tidak muncul di denah', () {
    expect(
      buildWallFootprints(
        path: path,
        items: [cabinet.copyWith(wallEdgeIndex: 9)],
      ),
      isEmpty,
    );
  });

  test('furnitur tinggi menabrak, furnitur rendah lewat di bawahnya', () {
    final prints = buildWallFootprints(path: path, items: const [cabinet]);

    const tall = FurnitureItem(
      id: 'f1',
      type: FurnitureType.wardrobe,
      xCm: 120,
      yCm: 10,
      widthCm: 40,
      lengthCm: 40,
    );

    const low = FurnitureItem(
      id: 'f2',
      type: FurnitureType.desk,
      xCm: 120,
      yCm: 10,
      widthCm: 40,
      lengthCm: 40,
    );

    expect(findWallHits(prints, [tall]).length, 1);
    expect(findWallHits(prints, [low]), isEmpty);
  });

  test('furnitur yang jauh dari dinding tidak dianggap menabrak', () {
    final prints = buildWallFootprints(path: path, items: const [cabinet]);

    const far = FurnitureItem(
      id: 'f3',
      type: FurnitureType.wardrobe,
      xCm: 120,
      yCm: 200,
      widthCm: 40,
      lengthCm: 40,
    );

    expect(findWallHits(prints, [far]), isEmpty);
  });

  test('fisik 3D: bersentuhan menolak, ada jarak vertikal tidak menabrak', () {
    const upperShelf = FurnitureItem(
      id: 'w2',
      type: FurnitureType.wallShelf,
      xCm: 110,
      yCm: 0,
      widthCm: 60,
      lengthCm: 30,
      heightCm: 25,
      elevationCm: 140,
      wallEdgeIndex: 0,
    );
    const lowerShelf = FurnitureItem(
      id: 'w3',
      type: FurnitureType.wallShelf,
      xCm: 110,
      yCm: 0,
      widthCm: 60,
      lengthCm: 30,
      heightCm: 25,
      elevationCm: 80,
      wallEdgeIndex: 0,
    );
    const desk = FurnitureItem(
      id: 'f4',
      type: FurnitureType.desk,
      xCm: 110,
      yCm: 0,
      widthCm: 60,
      lengthCm: 40,
    );
    const wardrobe = FurnitureItem(
      id: 'f5',
      type: FurnitureType.wardrobe,
      xCm: 110,
      yCm: 0,
      widthCm: 60,
      lengthCm: 40,
    );

    // Dua furnitur dinding bertumpuk pada ketinggian yang sama: bersentuhan.
    expect(itemsCollide3D(cabinet, upperShelf, path), isTrue);
    // Dua furnitur dinding berjarak secara vertikal: tidak bersentuhan.
    expect(itemsCollide3D(cabinet, lowerShelf, path), isFalse);
    // Meja di bawah rak dinding dengan jarak vertikal: tidak bersentuhan.
    expect(itemsCollide3D(upperShelf, desk, path), isFalse);
    // Lemari tinggi menembus rak dinding: bersentuhan.
    expect(itemsCollide3D(upperShelf, wardrobe, path), isTrue);
  });
}
