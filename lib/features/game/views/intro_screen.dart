import 'package:gravity_ball/core/constants/app_colors.dart';
import 'package:gravity_ball/core/widgets/banner_ad_widget.dart';
import 'package:gravity_ball/features/game/views/game_screen.dart';
import 'package:gravity_ball/core/utils/preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gravity_ball/core/bloc/consent_cubit.dart';
import 'package:gravity_ball/core/bloc/consent_state.dart';
import 'package:url_launcher/url_launcher.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<double> _scale;
  int _highScore = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _scale = Tween<double>(begin: 0.8, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _loadHighScore();
    _controller.forward();
  }

  Future<void> _loadHighScore() async {
    final prefs = Preferences();
    final score = await prefs.getHighScore();
    if (mounted) {
      setState(() {
        _highScore = score;
      });
    }
  }

  Future<void> openPrivacyPolicy() async {
    final Uri url = Uri.parse('https://coins-fountain.github.io/privacy-policy-games/');

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  void _startGame() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const GameScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/bg_wood.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black45, BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        Image.asset("assets/images/ball_premium.png", height: 100),
                        const SizedBox(height: 10),
                        const Text(
                          "GRAVITY",
                          style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2.0),
                        ),
                        const Text(
                          "LABYRINTH",
                          style: TextStyle(color: Colors.white70, fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: 4.0),
                        ),
                        const SizedBox(height: 30),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(16)),
                          child: Column(
                            children: [
                              const Text("HIGHEST LEVEL", style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 1.5)),
                              const SizedBox(height: 4),
                              Text(
                                "$_highScore",
                                style: const TextStyle(color: Colors.greenAccent, fontSize: 28, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.tileActive,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: _startGame,
                            child: const Text(
                              "START",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.black),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        BlocBuilder<ConsentCubit, ConsentState>(
                          builder: (context, state) {
                            bool isEea = false;
                            if (state is ConsentDetermined) {
                              isEea = state.isRequestLocationInEeaOrUk;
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
                                      style: TextStyle(color: Colors.white70, decoration: TextDecoration.underline, decorationColor: Colors.white54),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text("|", style: TextStyle(color: Colors.white54)),
                                  const SizedBox(width: 8),
                                ],
                                TextButton(
                                  onPressed: openPrivacyPolicy,
                                  child: const Text(
                                    "Privacy Policy",
                                    style: TextStyle(color: Colors.white70, decoration: TextDecoration.underline, decorationColor: Colors.white54),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 60),
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned(bottom: 0, left: 0, right: 0, child: BannerAdWidget()),
            ],
          ),
        ),
      ),
    );
  }
}
