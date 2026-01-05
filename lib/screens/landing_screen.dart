import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/widgets/feature_item.dart';
import 'login_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.emerald600, AppColors.emerald800],
          ),
        ),
        child: Stack(
          children: [
            // Background Pattern
            Positioned.fill(
              child: Opacity(
                opacity: 0.1,
                child: Image.network(
                  "https://www.transparenttextures.com/patterns/cubes.png",
                  repeat: ImageRepeat.repeat,
                  errorBuilder: (c, o, s) => Container(),
                ),
              ),
            ),

            // Main Content wrapped in LayoutBuilder for responsive calculations
            LayoutBuilder(
              builder: (context, constraints) {
                // Determine if we are in landscape/short screen mode
                final isLandscape = constraints.maxHeight < 600;

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    // Ensures the content is at least as tall as the screen
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      // IntrinsicHeight allows 'Spacer' to work inside SingleChildScrollView
                      child: SafeArea(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 32.0,
                            vertical: isLandscape ? 12.0 : 24.0,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Logo Section
                              Container(
                                padding: EdgeInsets.all(isLandscape ? 8 : 16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                  backgroundBlendMode: BlendMode.overlay,
                                ),
                                child: Icon(
                                  Icons.monitor_heart_outlined,
                                  size: isLandscape
                                      ? 40
                                      : 64, // Smaller on rotation
                                  color: Colors.white,
                                ),
                              ),

                              SizedBox(height: isLandscape ? 12 : 24),

                              Text(
                                "HillTrack Pulse",
                                style: TextStyle(
                                  fontSize: isLandscape ? 32 : 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: isLandscape ? 8 : 16),

                              Container(
                                height: 4,
                                width: 96,
                                color: AppColors.emerald300,
                              ),

                              SizedBox(height: isLandscape ? 8 : 16),

                              const Text(
                                "Healthcare Monitoring System",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: AppColors.emerald100,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: isLandscape ? 24 : 48),

                              // Features List Card
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                                child: const Column(
                                  children: [
                                    FeatureItem(
                                      icon: Icons.security,
                                      title: "Secure Access",
                                      description:
                                          "Role-based authentication for administrators and field volunteers",
                                    ),
                                    FeatureItem(
                                      icon: Icons.location_on_outlined,
                                      title: "Real-time Tracking",
                                      description:
                                          "Geospatial monitoring of health data across Rangamati Hill District",
                                    ),
                                    FeatureItem(
                                      icon: Icons.analytics_outlined,
                                      title: "Live Analytics",
                                      description:
                                          "Instant insights and disease outbreak detection",
                                    ),
                                  ],
                                ),
                              ),

                              // This Spacer pushes the button/footer down,
                              // but collapses nicely if we are scrolling in landscape
                              const Spacer(),

                              SizedBox(height: isLandscape ? 16 : 0),

                              // Get Started Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const LoginScreen(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppColors.emerald600,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 4,
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Get Started",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(height: isLandscape ? 16 : 32),

                              // Footer
                              const Text(
                                "Future Builders 2025 Hackathon\nNSU • BUET • AIUB",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.emerald200,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
