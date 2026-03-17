import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/level_cubit.dart';
import '../bloc/level_state.dart';
import '../flame_engine/gravity_game.dart';
import '../../game/views/intro_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/bloc/ad_cubit.dart';
import '../../../core/bloc/consent_cubit.dart';
import '../../../core/bloc/consent_state.dart';
import '../../../core/utils/preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LevelCubit()..startLevel(1),
      child: const GameScreenView(),
    );
  }
}

class GameScreenView extends StatelessWidget {
  const GameScreenView({super.key});

  Future<void> openPrivacyPolicy() async {
    final Uri url = Uri.parse(
      'https://coins-fountain.github.io/privacy-policy-games/',
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocConsumer<LevelCubit, LevelState>(
          listener: (context, state) {
            if (state is LevelCompleted) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: AppColors.tileInactive,
                  title: const Text("Level Completed!", style: TextStyle(color: Colors.white)),
                  content: Text("You passed Level ${state.levelNumber}!", style: const TextStyle(color: Colors.white70)),
                  actions: [
                    TextButton(
                      child: const Text("Next Level", style: TextStyle(color: Colors.greenAccent)),
                      onPressed: () async {
                        final levelCubit = context.read<LevelCubit>();
                        final adCubit = context.read<AdCubit>();
                        Navigator.pop(dialogContext);

                        final newLevel = state.levelNumber + 1;
                        final prefs = Preferences();
                        final currentHigh = await prefs.getHighScore();
                        if (newLevel > currentHigh) {
                          await prefs.saveHighScore(newLevel);
                        }

                        adCubit.showNextLevelInterstitial(onClosed: () {
                          levelCubit.nextLevel(state.levelNumber);
                        });
                      },
                    ),
                    TextButton(
                      child: const Text("Quit", style: TextStyle(color: Colors.redAccent)),
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const IntroScreen()), (route) => false);
                      },
                    )
                  ],
                ),
              );
            } else if (state is LevelFailed) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: AppColors.tileInactive,
                  title: const Text("Game Over", style: TextStyle(color: Colors.redAccent)),
                  content: Text("You fell into a trap on Level ${state.levelNumber}!", style: const TextStyle(color: Colors.white70)),
                  actions: [
                    TextButton(
                      child: const Text("Retry", style: TextStyle(color: Colors.white)),
                      onPressed: () {
                        final adCubit = context.read<AdCubit>();
                        final levelCubit = context.read<LevelCubit>();
                        final navigator = Navigator.of(context);
                        Navigator.pop(dialogContext);
                        Future.delayed(const Duration(milliseconds: 300), () {
                          bool earned = false;
                          adCubit.showRewardedAd(
                              onRewardEarned: () {
                                earned = true;
                              },
                              onAdFailed: () {
                                levelCubit.startLevel(state.levelNumber);
                              },
                              onAdDismissed: () {
                                if (earned) {
                                  levelCubit.startLevel(state.levelNumber);
                                } else {
                                  navigator.pushAndRemoveUntil(
                                      MaterialPageRoute(builder: (_) => const IntroScreen()),
                                          (route) => false
                                  );
                                }
                              }
                          );
                        });
                      },
                    ),
                    TextButton(
                      child: const Text("Quit", style: TextStyle(color: Colors.redAccent)),
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const IntroScreen()), (route) => false);
                      },
                    )
                  ],
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is LevelLoading) {
              return const Center(child: CircularProgressIndicator(color: Colors.greenAccent));
            } else if (state is LevelActive) {
              return Stack(
                children: [
                  GameWidget(
                    game: GravityBallGame(
                      currentLevel: state.levelNumber,
                      onLevelCompleted: () {
                        context.read<LevelCubit>().completeLevel(state.levelNumber);
                      },
                      onLevelFailed: () {
                        context.read<LevelCubit>().failLevel(state.levelNumber);
                      },
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Level ${state.levelNumber}",
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: BlocBuilder<ConsentCubit, ConsentState>(
                      builder: (context, consentState) {
                        bool isEea = false;
                        if (consentState is ConsentDetermined) {
                          isEea = consentState.isRequestLocationInEeaOrUk;
                        }
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isEea) ...[
                              TextButton(
                                onPressed: () async {
                                  await context.read<ConsentCubit>().showPrivacyOptions();
                                },
                                child: const Text(
                                  "Privacy Settings",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text("|", style: TextStyle(color: Colors.white54, fontSize: 12)),
                              const SizedBox(width: 8),
                            ],
                            TextButton(
                              onPressed: openPrivacyPolicy,
                              child: const Text(
                                "Privacy Policy",
                                style: TextStyle(
                                  color: Colors.white70,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
