import 'package:flutter/material.dart';

// TEAMMATE'S HOME SCREEN
import 'screens/home/homePage.dart' hide AppColors;

// MY THEME
import 'core/constants/app_colors.dart';

// MY AUTHENTICATION SCREENS
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/auth/screens/enterprise_login_screen.dart';
import 'features/auth/screens/enterprise_signup_screen.dart';

// MY OTHER SCREENS
import 'features/community/screens/create_community_screen.dart';
import 'features/found_item/screens/post_found_item_screen.dart';
import 'features/lost_item/screens/post_lost_item_screen.dart';
import 'screens/communities/browseScreen.dart';
import 'screens/communities/communities_dashboard/community_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Findy',
      debugShowCheckedModeBanner: false,

      // MY DARK BURGUNDY THEME
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.card,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          centerTitle: true,
        ),
      ),

      // FIRST SCREEN: MY LOGIN SCREEN
      home: const LoginScreen(),

      // APPLICATION ROUTES
      routes: {
        // Authentication
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),

        // Enterprise authentication
        '/enterprise-login': (context) => const EnterpriseLoginScreen(),
        '/enterprise-signup': (context) => const EnterpriseSignupScreen(),

        // TEAMMATE'S REAL HOME SCREEN
        '/normal-home': (context) => const HomePage(),
        '/community-browse': (context) => const CommunityBrowsePage(),
        '/community-dashboard': (context) => const CommunityShell(),

        // My item screens
        '/post-lost-item': (context) => const PostLostItemScreen(),
        '/post-found-item': (context) => const PostFoundItemScreen(),

        // My enterprise screen
        '/create-community': (context) => const CreateCommunityScreen(),
      },
    );
  }
}
