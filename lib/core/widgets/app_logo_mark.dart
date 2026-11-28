import 'package:material_ui/material_ui.dart';
import 'package:uts_mola/core/theme/app_colors.dart';

class AppLogoMark extends StatelessWidget {
  const AppLogoMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo Kelompok 4',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16), // Circle
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.only(bottom: size * 0.08),
            child: Text(
              'K4',
              style: TextStyle(
                color: AppColors.textOnPrimary,
                fontSize: size * 0.36,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
