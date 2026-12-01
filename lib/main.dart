import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uts_mola/core/constants/app_constants.dart';
import 'package:uts_mola/core/network/dio_client.dart';
import 'package:uts_mola/core/services/local_storage_service.dart';
import 'package:uts_mola/core/theme/app_theme.dart';
import 'package:uts_mola/data/models/profile_model.dart';
import 'package:uts_mola/data/repositories/auth_repository.dart';
import 'package:uts_mola/data/repositories/profile_repository.dart';
import 'package:uts_mola/data/services/auth_service.dart';
import 'package:uts_mola/data/services/profile_service.dart';
import 'package:uts_mola/viewmodels/login_viewmodel.dart';
import 'package:uts_mola/viewmodels/profile_viewmodel.dart';
import 'package:uts_mola/viewmodels/register_viewmodel.dart';
import 'package:uts_mola/viewmodels/splash_viewmodel.dart';
import 'package:uts_mola/views/auth/login_view.dart';
import 'package:uts_mola/views/auth/register_view.dart';
import 'package:uts_mola/views/profile/profile_view.dart';
import 'package:uts_mola/views/splash/splash_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final dioClient = DioClient(
    storage: storage,
    onUnauthorized: (message) {
      MyApp.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/login',
        (_) => false,
        arguments: message,
      );
      MyApp.scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(message)),
      );
    },
  );

  final authService = AuthApiService(dioClient);
  final authRepository = AuthRepository(
    authService: authService,
    storage: storage,
  );
  final profileService = ProfileApiService(dioClient);
  final profileRepository = ProfileRepository(
    profileService: profileService,
    storage: storage,
  );

  runApp(
    MyApp(authRepository: authRepository, profileRepository: profileRepository),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.authRepository,
    this.profileRepository,
    this.splashDuration = const Duration(milliseconds: 1200),
    this.registerRedirectDelay = const Duration(seconds: 2),
  });

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  final AuthRepository authRepository;
  final ProfileRepository? profileRepository;
  final Duration splashDuration;
  final Duration registerRedirectDelay;

  @override
  Widget build(BuildContext context) {
    final effectiveProfileRepo =
        profileRepository ??
        ProfileRepository(
          profileService: _AuthFallbackProfileService(
            authRepository.authService,
          ),
          storage: authRepository.storage,
        );

    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<ProfileRepository>.value(value: effectiveProfileRepo),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: navigatorKey,
        scaffoldMessengerKey: scaffoldMessengerKey,
        initialRoute: '/',
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ChangeNotifierProvider<SplashViewModel>(
            create: (ctx) => SplashViewModel(ctx.read<AuthRepository>()),
            child: SplashView(displayDuration: splashDuration),
          ),
        );
      case '/register':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ChangeNotifierProvider<RegisterViewModel>(
            create: (ctx) => RegisterViewModel(ctx.read<AuthRepository>()),
            child: RegisterView(successRedirectDelay: registerRedirectDelay),
          ),
        );
      case '/login':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ChangeNotifierProvider<LoginViewModel>(
            create: (ctx) => LoginViewModel(ctx.read<AuthRepository>()),
            child: const LoginView(),
          ),
        );
      case '/profile':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ChangeNotifierProvider<ProfileViewModel>(
            create: (ctx) => ProfileViewModel(
              profileRepository: ctx.read<ProfileRepository>(),
              authRepository: ctx.read<AuthRepository>(),
            ),
            child: const ProfileView(),
          ),
        );
      case '/user-home':
      case '/admin-dashboard':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ChangeNotifierProvider<ProfileViewModel>(
            create: (ctx) => ProfileViewModel(
              profileRepository: ctx.read<ProfileRepository>(),
              authRepository: ctx.read<AuthRepository>(),
            ),
            child: const ProfileView(),
          ),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ChangeNotifierProvider<SplashViewModel>(
            create: (ctx) => SplashViewModel(ctx.read<AuthRepository>()),
            child: SplashView(displayDuration: splashDuration),
          ),
        );
    }
  }
}

class _AuthFallbackProfileService implements ProfileService {
  _AuthFallbackProfileService(this._authService);

  final AuthService _authService;

  @override
  Future<UserProfileModel> getProfile() => _authService.getProfile();

  @override
  Future<ProfileMutationResponse> updateProfile(Map<String, dynamic> payload) {
    throw UnimplementedError();
  }

  @override
  Future<ProfileMutationResponse> uploadAvatar({
    required List<int> bytes,
    required String fileName,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<String> deleteAvatar() {
    throw UnimplementedError();
  }
}
