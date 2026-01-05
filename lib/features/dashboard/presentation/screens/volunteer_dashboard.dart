import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/navigation_menu.dart';
import '../../../data_entry/presentation/screens/data_entry_view.dart';
import '../../../medical_assistant/presentation/screens/medical_assistant_view.dart';
import '../../../emergency_contacts/presentation/screens/emergency_contacts_view.dart';
import '../../../leaderboard/presentation/screens/leaderboard_view.dart';
import '../../../credentials/presentation/screens/credentials_view.dart';

// ============================================
// VOLUNTEER DASHBOARD - Main App Interface
// ============================================
// Central hub with navigation between app features
// Includes Supabase logout functionality

class VolunteerDashboard extends StatefulWidget {
  const VolunteerDashboard({super.key});

  @override
  State<VolunteerDashboard> createState() => _VolunteerDashboardState();
}

class _VolunteerDashboardState extends State<VolunteerDashboard> {
  String _activeView = 'dataEntry';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ============================================
  // LOGOUT HANDLER - Supabase Sign Out
  // ============================================
  // Logs out user and returns to landing screen
  // Why async: Network call to invalidate session on server
  Future<void> _handleLogout() async {
    try {
      // Show confirmation dialog
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Logout'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      // ============================================
      // SUPABASE SIGN OUT
      // ============================================
      // This method:
      // 1. Invalidates the current session on server
      // 2. Clears local session storage
      // 3. Triggers auth state change (StreamBuilder in main.dart detects this)
      // 4. User is automatically redirected to LandingScreen by StreamBuilder
      await Supabase.instance.client.auth.signOut();

      // No need to manually navigate - StreamBuilder in main.dart handles it
      // The auth.onAuthStateChange stream will emit, causing automatic navigation
    } catch (e) {
      // ============================================
      // ERROR HANDLING
      // ============================================
      // Show error if logout fails (rare, usually network issues)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $e'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    }
  }

  Widget _getView() {
    switch (_activeView) {
      case 'dataEntry':
        return const DataEntryView();
      case 'medicalAssistant': // Maps to AI Assistant
      case 'aiAssistant':
        return const MedicalAssistantView();
      case 'emergencyContacts':
        return const EmergencyContactsView();
      case 'leaderboard':
        return const LeaderboardView();
      case 'credentials':
        return const CredentialsView();
      default:
        return const DataEntryView();
    }
  }

  String _getTitle() {
    switch (_activeView) {
      case 'dataEntry':
        return "Data Entry";
      case 'aiAssistant':
        return "AI Assistant";
      case 'emergencyContacts':
        return "Emergency Contacts";
      case 'leaderboard':
        return "Leaderboard";
      case 'credentials':
        return "My Credentials";
      default:
        return "HillTrack";
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 900;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.slate50,
          appBar: !isDesktop
              ? AppBar(
                  backgroundColor: Colors.white,
                  elevation: 1,
                  leading: IconButton(
                    icon: const Icon(Icons.menu, color: AppColors.slate800),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  title: Text(
                    _getTitle(),
                    style: const TextStyle(
                      color: AppColors.slate800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: [
                    // ============================================
                    // LOGOUT BUTTON (Mobile AppBar)
                    // ============================================
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.red),
                      tooltip: 'Sign Out',
                      onPressed: _handleLogout, // Proper Supabase logout
                    ),
                  ],
                )
              : null,
          drawer: !isDesktop
              ? Drawer(
                  child: NavigationMenu(
                    activeView: _activeView,
                    onSelect: (view) {
                      setState(() => _activeView = view);
                      Navigator.pop(context); // Close drawer
                    },
                    onLogout: _handleLogout, // Proper Supabase logout
                  ),
                )
              : null,
          body: Row(
            children: [
              // Sidebar for Desktop
              if (isDesktop)
                NavigationMenu(
                  activeView: _activeView,
                  onSelect: (view) => setState(() => _activeView = view),
                  onLogout: _handleLogout, // Proper Supabase logout
                ),

              // Main Content Area
              Expanded(
                child: Container(
                  color: AppColors.slate50,
                  child: Column(
                    children: [
                      if (isDesktop) ...[
                        Container(
                          height: 80,
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          color: AppColors.slate50,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _getTitle(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slate800,
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                      Expanded(child: _getView()),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
