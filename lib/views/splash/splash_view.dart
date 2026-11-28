import 'dart:async';

import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_mola/core/constants/app_constants.dart';
import 'package:uts_mola/core/theme/app_colors.dart';
import 'package:uts_mola/core/theme/app_spacing.dart';
import 'package:uts_mola/core/theme/app_typography.dart';
import 'package:uts_mola/core/widgets/app_logo_mark.dart';

class SplashView extends StatefulWidget {
  const SplashView({
    super.key,
    this.displayDuration = const Duration(seconds: 2),
  });

  final Duration displayDuration;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.displayDuration, () {
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacementNamed('/register');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogoMark(size: 80),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppConstants.appName,
                  style: AppTypography.heading1,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  AppConstants.appTagline,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),

                Lottie.asset(
                  AppConstants.lottieSplash,
                  width: 112,
                  height: 112,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Memuat aplikasi...', style: AppTypography.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
