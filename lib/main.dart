import 'package:material_ui/material_ui.dart';
import 'package:uts_mola/core/constants/app_constants.dart';
import 'package:uts_mola/core/theme/app_theme.dart';
import 'package:uts_mola/views/auth/login_view.dart';
import 'package:uts_mola/views/auth/register_view.dart';
import 'package:uts_mola/views/profile/profile_view.dart';
import 'package:uts_mola/views/splash/splash_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.splashDuration = const Duration(seconds: 2),
  });

  final Duration splashDuration;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (_) => SplashView(displayDuration: splashDuration),
        '/register': (_) => const RegisterView(),
        '/login': (_) => const LoginView(),
        '/profile': (_) => const ProfileView(),
      },
    );
  }
}
