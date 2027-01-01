import 'package:material_ui/material_ui.dart';

import 'furniture_item.dart';

enum FurnitureCategory { sleeping, seating, work, storage, dining, wall, other }

extension FurnitureTypeStyle on FurnitureType {
  IconData get icon {
    switch (this) {
      case FurnitureType.bed:
        return Icons.bed_outlined;
      case FurnitureType.sofa:
        return Icons.weekend_outlined;
      case FurnitureType.desk:
        return Icons.desk_outlined;
      case FurnitureType.chair:
        return Icons.chair_outlined;
      case FurnitureType.wardrobe:
        return Icons.inventory_2_outlined;
      case FurnitureType.diningTable:
        return Icons.table_restaurant_outlined;
      case FurnitureType.bookshelf:
        return Icons.menu_book_outlined;
      case FurnitureType.tvStand:
        return Icons.tv_outlined;
      case FurnitureType.coffeeTable:
        return Icons.local_cafe_outlined;
      case FurnitureType.nightstand:
        return Icons.nightlight_outlined;
      case FurnitureType.stool:
        return Icons.chair_outlined;
      case FurnitureType.rug:
        return Icons.texture;
      case FurnitureType.refrigerator:
        return Icons.kitchen_outlined;
      case FurnitureType.plant:
        return Icons.local_florist_outlined;
      case FurnitureType.wallShelf:
        return Icons.shelves;
      case FurnitureType.wallCabinet:
        return Icons.kitchen_outlined;
      case FurnitureType.wallWindow:
        return Icons.window_outlined;
      case FurnitureType.wallDoor:
        return Icons.door_front_door_outlined;
      case FurnitureType.custom:
        return Icons.category_outlined;
    }
  }

  Color get color {
    switch (this) {
      case FurnitureType.bed:
        return const Color(0xFFD8C6AA);
      case FurnitureType.sofa:
        return const Color(0xFFB8C8B1);
      case FurnitureType.desk:
        return const Color(0xFFE4D3B8);
      case FurnitureType.chair:
        return const Color(0xFFC7D6D0);
      case FurnitureType.wardrobe:
        return const Color(0xFFD7C5BB);
      case FurnitureType.diningTable:
        return const Color(0xFFE2D8A9);
      case FurnitureType.bookshelf:
        return const Color(0xFFCDB79E);
      case FurnitureType.tvStand:
        return const Color(0xFFC9B6A3);
      case FurnitureType.coffeeTable:
        return const Color(0xFFDCC9A6);
      case FurnitureType.nightstand:
        return const Color(0xFFD6C3B0);
      case FurnitureType.stool:
        return const Color(0xFFBFCBC2);
      case FurnitureType.rug:
        return const Color(0xFFD9C2C6);
      case FurnitureType.refrigerator:
        return const Color(0xFFC7D2D8);
      case FurnitureType.plant:
        return const Color(0xFFB5CBA8);
      case FurnitureType.wallShelf:
        return const Color(0xFFD8CCB8);
      case FurnitureType.wallCabinet:
        return const Color(0xFFCFC7BC);
      case FurnitureType.wallWindow:
        return const Color(0xFFBFD9E6);
      case FurnitureType.wallDoor:
        return const Color(0xFFD2C2AE);
      case FurnitureType.custom:
        return const Color(0xFFD0C7E8);
    }
  }

  FurnitureCategory get category {
    switch (this) {
      case FurnitureType.bed:
        return FurnitureCategory.sleeping;
      case FurnitureType.nightstand:
        return FurnitureCategory.sleeping;
      case FurnitureType.sofa:
      case FurnitureType.chair:
      case FurnitureType.stool:
        return FurnitureCategory.seating;
      case FurnitureType.desk:
        return FurnitureCategory.work;
      case FurnitureType.wardrobe:
      case FurnitureType.bookshelf:
      case FurnitureType.tvStand:
      case FurnitureType.refrigerator:
        return FurnitureCategory.storage;
      case FurnitureType.diningTable:
      case FurnitureType.coffeeTable:
        return FurnitureCategory.dining;
      case FurnitureType.wallShelf:
      case FurnitureType.wallCabinet:
      case FurnitureType.wallWindow:
      case FurnitureType.wallDoor:
        return FurnitureCategory.wall;
      case FurnitureType.rug:
      case FurnitureType.plant:
      case FurnitureType.custom:
        return FurnitureCategory.other;
    }
  }

  /// Karpet dan tanaman boleh bertumpuk dengan furnitur lain.
  bool get allowsFloorOverlap {
    switch (this) {
      case FurnitureType.rug:
      case FurnitureType.plant:
        return true;
      default:
        return false;
    }
  }
}
