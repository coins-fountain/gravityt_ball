import 'package:flame_forge2d/flame_forge2d.dart';
import '../components/wall.dart';
import '../components/ball.dart';
import '../components/hole.dart';
import '../components/trap.dart';

class LevelManager {
  static const double tileSize = 4.0; 

  static List<BodyComponent> buildLevel(List<String> mapData) {
    List<BodyComponent> components = [];
    final rows = mapData.length;
    final cols = mapData[0].length;
    final offsetX = -(cols * tileSize) / 2;
    final offsetY = -(rows * tileSize) / 2;

    for (int row = 0; row < rows; row++) {
      String line = mapData[row];
      for (int col = 0; col < line.length; col++) {
        String char = line[col];
        Vector2 position = Vector2(
          offsetX + (col * tileSize) + (tileSize / 2),
          offsetY + (row * tileSize) + (tileSize / 2),
        );
        switch (char) {
          case 'W':
            components.add(Wall(initialPosition: position, initialSize: Vector2(tileSize, tileSize)));
            break;
          case 'S':
            components.add(Ball(initialPosition: position, radius: tileSize * 0.35));
            break;
          case 'E':
            components.add(Hole(initialPosition: position, radius: tileSize * 0.9));
            break;
          case 'X':
            components.add(Trap(initialPosition: position, radius: tileSize * 0.5));
            break;
        }
      }
    }
    return components;
  }
}
