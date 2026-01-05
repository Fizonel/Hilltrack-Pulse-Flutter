import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hilltrack_pulse/features/dashboard/presentation/screens/volunteer_dashboard.dart';
import '../core/constants/app_colors.dart';
import '../core/widgets/custom_text_field.dart';

// ============================================
// LOGIN SCREEN - Supabase Authentication
// ============================================
// This screen handles user authentication using Supabase Auth
// Supports email/password login with proper error handling

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ============================================
  // CONTROLLERS - Changed to email/password
  // ============================================
  // Updated from mock "Volunteer ID" and "Location Code" to real auth fields
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Loading state to show spinner during authentication
  bool _isLoading = false;

  // ============================================
  // AUTHENTICATION HANDLER
  // ============================================
  // Handles login logic using Supabase Auth
  // Why async: Network call to Supabase servers takes time
  Future<void> _handleLogin() async {
    // Validate input fields
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _showError('Please enter both email and password');
      return;
    }

    // Show loading state
    setState(() {
      _isLoading = true;
    });

    try {
      // ============================================
      // SUPABASE AUTHENTICATION
      // ============================================
      // signInWithPassword() authenticates user with email/password
      // This method:
      // 1. Sends credentials to Supabase Auth
      // 2. Validates credentials against database
      // 3. Returns session token if valid
      // 4. Automatically stores session for persistence
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Check if authentication was successful
      if (response.session != null && mounted) {
        // ============================================
        // NAVIGATION STACK MANAGEMENT (Critical Fix)
        // ============================================
        // Use pushReplacement instead of push to clear navigation stack
        // Why: Prevents back button from going back to login screen
        // Result: After login, back button exits app instead of showing login
        // Alternative: Navigator.pushNamedAndRemoveUntil('/', (route) => false)
        if (!mounted) return;

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const VolunteerDashboard()),
          (route) => false, // Remove all previous routes
        );
      }
    } on AuthException catch (e) {
      // ============================================
      // AUTHENTICATION ERROR HANDLING
      // ============================================
      // AuthException is thrown by Supabase for auth-specific errors
      // Common errors:
      // - Invalid email/password
      // - User not found
      // - Email not confirmed
      // - Rate limit exceeded
      if (mounted) {
        _showError(e.message);
      }
    } catch (e) {
      // ============================================
      // GENERAL ERROR HANDLING
      // ============================================
      // Catches network errors, timeouts, etc.
      if (mounted) {
        _showError('An unexpected error occurred. Please try again.');
      }
    } finally {
      // Hide loading state regardless of success/failure
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================
  // ERROR DISPLAY HELPER
  // ============================================
  // Shows error messages to user via SnackBar
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.slate700),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Mobile Logo (Visible on screen)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.monitor_heart_outlined,
                    color: AppColors.emerald600,
                    size: 40,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "HillTrack Pulse",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slate800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                "Healthcare Monitoring System",
                style: TextStyle(color: AppColors.slate600, fontSize: 14),
              ),
              const SizedBox(height: 32),

              // Login Card
              Container(
                constraints: const BoxConstraints(maxWidth: 450),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Welcome Back",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.slate800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Sign in to enter field data",
                        style: TextStyle(
                          color: AppColors.slate600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ============================================
                      // EMAIL INPUT FIELD
                      // ============================================
                      CustomTextField(
                        label: "Email",
                        placeholder: "volunteer@hilltrack.org",
                        icon: Icons.email_outlined,
                        controller: _emailController,
                        maxLines: 0,
                      ),
                      const SizedBox(height: 20),

                      // ============================================
                      // PASSWORD INPUT FIELD
                      // ============================================
                      CustomTextField(
                        label: "Password",
                        placeholder: "Enter your password",
                        icon: Icons.lock_outline,
                        controller: _passwordController,
                        maxLines: 0,
                        isPassword: true, // Hide password characters
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "First time? Create account in Supabase Dashboard",
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.slate500,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ============================================
                      // SIGN IN BUTTON
                      // ============================================
                      // Calls _handleLogin() which authenticates with Supabase
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : _handleLogin, // Disable when loading
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.emerald600,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 4,
                            shadowColor: AppColors.emerald600.withOpacity(0.4),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.lock_outline,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      "Sign In",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 24),
                      const Divider(color: AppColors.slate200),
                      const SizedBox(height: 24),

                      const Center(
                        child: Text(
                          "Secured access for Rangamati Hill District Healthcare Network",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.slate500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================
  // CLEANUP
  // ============================================
  // Dispose controllers when widget is removed to prevent memory leaks
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
