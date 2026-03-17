import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:gravity_ball/core/bloc/ad_cubit.dart';
import 'package:gravity_ball/core/bloc/ad_state.dart';

class BannerAdWidget extends StatelessWidget {
  const BannerAdWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdCubit, AdState>(
      builder: (context, state) {
        if (state is AdLoaded && state.isBannerAdLoaded && state.bannerAd != null) {
          final ad = state.bannerAd!;
          return Container(
            alignment: Alignment.center,
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
