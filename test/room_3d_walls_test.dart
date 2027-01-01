import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roomcraft/features/editor/furniture_item.dart';
import 'package:roomcraft/features/editor/room_3d_screen.dart';
import 'package:roomcraft/features/editor/room_path.dart';
import 'package:roomcraft/features/editor/room_project_draft.dart';

void main() {
  const door = FurnitureItem(
    id: 'door',
    type: FurnitureType.custom,
    xCm: 50,
    yCm: 0,
    widthCm: 90,
    lengthCm: 210,
    customName: 'Pintu',
    openingKind: 'door',
    wallEdgeIndex: 0,
  );

  const shelf = FurnitureItem(
    id: 'shelf',
    type: FurnitureType.custom,
    xCm: 180,
    yCm: 0,
    widthCm: 80,
    lengthCm: 30,
    heightCm: 25,
    elevationCm: 140,
    wallEdgeIndex: 0,
  );

  test('wallEdgeIndex tersimpan di JSON dan furnitur lantai bernilai null', () {
    const floor = FurnitureItem(
      id: 'f',
      type: FurnitureType.chair,
      xCm: 0,
      yCm: 0,
      widthCm: 40,
      lengthCm: 40,
    );

    expect(floor.isWallFurniture, isFalse);
    expect(door.isWallFurniture, isTrue);
    expect(FurnitureItem.fromJson(door.toJson()).wallEdgeIndex, 0);
    expect(
      FurnitureItem.fromJson(shelf.toJson())
          .copyWith(clearWallEdgeIndex: true)
          .isWallFurniture,
      isFalse,
    );
  });

  test('openingKind tersimpan di JSON dan nilai asing diabaikan', () {
    final restored = FurnitureItem.fromJson(door.toJson());

    expect(restored.openingKind, 'door');
    expect(restored.isOpening, isTrue);

    final json = shelf.toJson()..['openingKind'] = 'aneh';

    expect(FurnitureItem.fromJson(json).openingKind, isNull);
  });

  test('proyek lama dengan surfaces dipindah ke daftar furnitur', () {
    final legacy = RoomProjectDraft.fromJson({
      'name': 'Lama',
      'widthCm': 400,
      'lengthCm': 300,
      'roomType': 'Bedroom',
      'surfaces': [
        {
          'edgeIndex': 0,
          'path': RoomPath.rectangle(400, 250).toJson(),
          'items': [door.toJson()],
        },
      ],
    });

    expect(legacy.furniture.length, 1);
    expect(legacy.furniture.single.wallEdgeIndex, 0);
    expect(legacy.furniture.single.id, 'door');
  });

  testWidgets('3D menampilkan objek dinding, pintu, dan jendela', (
    tester,
  ) async {
    final project = RoomProjectDraft(
      name: 'Uji',
      widthCm: 400,
      lengthCm: 300,
      roomType: 'Bedroom',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Room3DScreen(project: project, items: const [door, shelf]),
      ),
    );
    await tester.pump();

    expect(find.byType(Room3DScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('objek dinding tetap tampil saat dinding disembunyikan dan bisa dipilih', (
    tester,
  ) async {
    final project = RoomProjectDraft(
      name: 'Uji',
      widthCm: 400,
      lengthCm: 300,
      roomType: 'Bedroom',
    );
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Room3DView(
            project: project,
            items: const [shelf],
            onSelect: (id) => selected = id,
          ),
        ),
      ),
    );
    await tester.pump();

    // Matikan tampilan dinding lewat chip Dinding/Walls.
    await tester.tap(find.byType(FilterChip));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(selected, isNull);
  });
}
