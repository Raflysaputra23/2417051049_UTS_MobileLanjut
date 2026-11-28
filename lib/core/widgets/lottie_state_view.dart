import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_mola/core/theme/app_colors.dart';
import 'package:uts_mola/core/theme/app_spacing.dart';
import 'package:uts_mola/core/theme/app_typography.dart';
import 'package:uts_mola/core/widgets/app_button.dart';

class LottieStateView extends StatelessWidget {
  const LottieStateView({
    super.key,
    required this.assetPath,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.repeat = true,
    this.animationSize = 160,
  });

  final String assetPath;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool repeat;
  final double animationSize;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                assetPath,
                width: animationSize,
                height: animationSize,
                repeat: repeat,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                style: AppTypography.heading2,
                textAlign: TextAlign.center,
              ),
              if (description != null && description!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  description!,
                  style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
