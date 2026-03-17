import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gravity_ball/core/bloc/ad_cubit.dart';
import 'package:gravity_ball/core/bloc/consent_cubit.dart';
import 'package:gravity_ball/features/game/views/intro_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ConsentCubit>(
          create: (_) => ConsentCubit(),
        ),
        BlocProvider<AdCubit>(
          create: (context) => AdCubit(
            consentCubit: context.read<ConsentCubit>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gravity Labyrinth',
      home: IntroScreen(),
    );
  }
}
