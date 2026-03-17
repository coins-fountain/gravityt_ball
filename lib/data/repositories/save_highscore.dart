import 'package:gravity_ball/data/repositories/score_repositories.dart';

class SaveHighScore {
  final ScoreRepository repository;

  SaveHighScore(this.repository);

  Future<void> call(int score) {
    return repository.saveHighScore(score);
  }
}