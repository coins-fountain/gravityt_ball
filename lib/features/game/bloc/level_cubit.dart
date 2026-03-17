import 'package:flutter_bloc/flutter_bloc.dart';
import 'level_state.dart';

class LevelCubit extends Cubit<LevelState> {
  LevelCubit() : super(LevelLoading());

  void startLevel(int level) {
    emit(LevelLoading());
    Future.delayed(const Duration(milliseconds: 100), () {
      emit(LevelActive(level));
    });
  }

  void completeLevel(int level) {
    emit(LevelCompleted(level));
  }

  void nextLevel(int currentLevel) {
    startLevel(currentLevel + 1);
  }

  void failLevel(int level) {
    emit(LevelFailed(level));
  }
}
