import 'dart:math';
import 'dart:collection';

class LevelData {
  // W = Wall
  // . = Empty Space (Bisa diisi S, E, atau X)
  static int? _lastLevelGenerated;
  static List<String>? _lastMapGenerated;

  static const List<String> baseMap1 = [
    "WWWWWWWWWWW",
    "W.........W",
    "W.W..W.W..W",
    "W.W....W..W",
    "W.W....W..W",
    "W.WWWWWW..W",
    "W.........W",
    "W..WWWW...W",
    "W..W...W..W",
    "W..W.W.W..W",
    "W..W.W.W..W",
    "W..W...W..W",
    "W..WWWWW..W",
    "W.........W",
    "W.........W",
    "WWWWWWWWWWW",
  ];

  static List<String> getMap(int levelIndex) {
    return baseMap1;
  }

  static List<String> generateDynamicMap(List<String> baseMap, {int trapCount = 3}) {
    List<List<String>> grid;
    bool isValid = false;
    int maxAttempts = 50;
    int attempts = 0;
    final random = Random();
    do {
      attempts++;
      grid = baseMap.map((row) => row.split('')).toList();
      List<Point<int>> emptySpaces = [];
      for (int y = 0; y < grid.length; y++) {
        for (int x = 0; x < grid[y].length; x++) {
          if (grid[y][x] == '.') emptySpaces.add(Point(x, y));
        }
      }

      if (emptySpaces.length < trapCount + 2) {
        throw Exception("Map terlalu sempit buat nampung semua trap!");
      }
      emptySpaces.shuffle(random);
      Point<int> startPos = emptySpaces.removeLast();
      grid[startPos.y][startPos.x] = 'S';
      Point<int>? endPos;
      for (int i = 0; i < emptySpaces.length; i++) {
        if (emptySpaces[i].distanceTo(startPos) > 5.0) {
          endPos = emptySpaces[i];
          emptySpaces.removeAt(i);
          break;
        }
      }
      endPos ??= emptySpaces.removeLast();
      grid[endPos.y][endPos.x] = 'E';
      for (int i = 0; i < trapCount; i++) {
        Point<int> trapPos = emptySpaces.removeLast();
        grid[trapPos.y][trapPos.x] = 'X';
      }
      isValid = _hasValidPath(grid, startPos, endPos);
      if (attempts > 20 && trapCount > 0) trapCount--;
    } while (!isValid && attempts < maxAttempts);
    return grid.map((row) => row.join('')).toList();
  }
  static bool _hasValidPath(List<List<String>> grid, Point<int> start, Point<int> end) {
    int rows = grid.length;
    int cols = grid[0].length;
    Set<String> visited = {};
    Queue<Point<int>> queue = Queue<Point<int>>();

    queue.add(start);
    visited.add('${start.x},${start.y}');
    List<Point<int>> directions = [
      Point(0, -1), Point(0, 1), Point(-1, 0), Point(1, 0)
    ];

    while (queue.isNotEmpty) {
      Point<int> current = queue.removeFirst();
      if (current.x == end.x && current.y == end.y) {
        return true;
      }
      for (var dir in directions) {
        int nextX = current.x + dir.x;
        int nextY = current.y + dir.y;
        if (nextY >= 0 && nextY < rows && nextX >= 0 && nextX < cols) {
          String cell = grid[nextY][nextX];
          String nextCoord = '$nextX,$nextY';
          if (cell != 'W' && cell != 'X' && !visited.contains(nextCoord)) {
            visited.add(nextCoord);
            queue.add(Point(nextX, nextY));
          }
        }
      }
    }
    return false;
  }

  static List<String> getLevelMapCached(int levelIndex) {
    if (_lastLevelGenerated == levelIndex && _lastMapGenerated != null) {
      return _lastMapGenerated!;
    }
    List<String> baseMap = getMap(levelIndex);
    int trapCount = 2 + levelIndex;

    _lastMapGenerated = generateDynamicMap(baseMap, trapCount: trapCount);
    _lastLevelGenerated = levelIndex;

    return _lastMapGenerated!;
  }
}