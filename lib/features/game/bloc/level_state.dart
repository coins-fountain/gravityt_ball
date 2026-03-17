abstract class LevelState {}

class LevelLoading extends LevelState {}

class LevelActive extends LevelState {
  final int levelNumber;
  LevelActive(this.levelNumber);
}

class LevelCompleted extends LevelState {
  final int levelNumber;
  LevelCompleted(this.levelNumber);
}

class LevelFailed extends LevelState {
  final int levelNumber;
  LevelFailed(this.levelNumber);
}
