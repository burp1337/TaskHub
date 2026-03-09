import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/routes.dart';
import 'app/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file.
  await dotenv.load(fileName: '.env');

  // Initialize the Supabase client.
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const MiniTaskHubApp());
}

/// Root widget of the Mini TaskHub application.
///
/// Sets up [MultiProvider] for state management and configures
/// the app theme (with light/dark toggle), routes, and initial screen.
class MiniTaskHubApp extends StatelessWidget {
  const MiniTaskHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (_, themeProvider, __) {
          return MaterialApp(
            title: 'Mini TaskHub',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.themeMode,
            onGenerateRoute: AppRouter.generateRoute,
            home: _AuthGate(),
          );
        },
      ),
    );
  }
}

/// Determines the initial screen based on authentication state.
///
/// If the user is already signed in, they go straight to the dashboard.
/// Otherwise, they see the login screen.
class _AuthGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isAuthenticated = SupabaseService.instance.isAuthenticated;

    // Navigate to the appropriate screen after the first frame to avoid
    // building during the widget tree construction.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushReplacementNamed(
        context,
        isAuthenticated ? AppRoutes.dashboard : AppRoutes.login,
      );
    });

    // Show a branded splash while redirecting.
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF5C842)),
        ),
      ),
    );
  }
}
