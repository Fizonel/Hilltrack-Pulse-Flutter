import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/landing_screen.dart';
import 'features/dashboard/presentation/screens/volunteer_dashboard.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/api_config.dart';
import 'core/services/flagged_patients_service.dart';

// ============================================
// MAIN ENTRY POINT
// ============================================
// This is where the app starts. We initialize Supabase BEFORE running the app
// to ensure authentication is ready when the app loads.
void main() async {
  // Required for async operations before runApp()
  // Ensures Flutter bindings are initialized before Supabase
  WidgetsFlutterBinding.ensureInitialized();

  // ============================================
  // HIVE INITIALIZATION (Local Storage)
  // ============================================
  // Initialize Hive for local storage (offline queue, flagged patients)
  await Hive.initFlutter();

  // Initialize flagged patients service
  final flaggedPatientsService = FlaggedPatientsService();
  await flaggedPatientsService.init();

  // ============================================
  // SUPABASE INITIALIZATION
  // ============================================
  // Initialize Supabase with project credentials
  // This must happen BEFORE runApp() to enable persistent authentication
  // Why: Supabase needs to check if user has an existing session on app start
  await Supabase.initialize(
    url: ApiConfig.supabaseUrl,
    anonKey: ApiConfig.supabaseAnonKey,
    // Enable debug mode in development to see auth state changes
    // Set to false in production
    // debug: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HillTrack Pulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.emerald600,
        scaffoldBackgroundColor: AppColors.slate50,
        // Optional: Add Google Fonts here if added to pubspec
        // fontFamily: GoogleFonts.inter().fontFamily,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: AppColors.emerald600,
          secondary: AppColors.emerald500,
        ),
        useMaterial3: true,
      ),
      // ============================================
      // PERSISTENT AUTHENTICATION HANDLER
      // ============================================
      // StreamBuilder listens to Supabase auth state changes in real-time
      // This solves the "back button problem" by making the dashboard the root
      // when authenticated, preventing navigation back to login
      home: StreamBuilder<AuthState>(
        // Listen to authentication state changes
        // This stream emits whenever:
        // - User logs in
        // - User logs out
        // - Session is restored from storage on app restart
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          // Show loading spinner while checking auth state
          // This appears briefly on app start while Supabase checks for session
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppColors.emerald600),
              ),
            );
          }

          // ============================================
          // AUTHENTICATION DECISION LOGIC
          // ============================================
          // Check if user has an active session
          // snapshot.data?.session contains user authentication data
          final session = snapshot.data?.session;

          // If session exists: User is logged in
          // Show VolunteerDashboard as the ROOT of navigation stack
          // Why: This prevents back button from going to login screen
          // Result: Back button will exit app instead of showing login
          if (session != null) {
            return const VolunteerDashboard();
          }

          // If no session: User is NOT logged in
          // Show LandingScreen (which leads to login)
          return const LandingScreen();
        },
      ),
    );
  }
}
