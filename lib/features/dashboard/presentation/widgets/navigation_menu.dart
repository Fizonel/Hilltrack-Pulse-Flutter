import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_colors.dart';

class NavigationMenu extends StatefulWidget {
  final String activeView;
  final Function(String) onSelect;
  final VoidCallback onLogout;

  const NavigationMenu({
    super.key,
    required this.activeView,
    required this.onSelect,
    required this.onLogout,
  });

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  String _userName = "Field Volunteer";
  static const String _userNameKey = 'cached_user_name';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  /// Load user profile from cache first, then fetch from Supabase if needed
  Future<void> _loadUserProfile() async {
    // Load from cache first
    final prefs = await SharedPreferences.getInstance();
    final cachedName = prefs.getString(_userNameKey);

    if (cachedName != null && mounted) {
      setState(() {
        _userName = cachedName;
      });
    }

    // Fetch from Supabase in background and update cache
    _fetchAndCacheUserProfile();
  }

  /// Fetch user profile from Supabase and cache it
  Future<void> _fetchAndCacheUserProfile() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      final response = await Supabase.instance.client
          .from('profiles')
          .select('full_name')
          .eq('id', userId)
          .single();

      final fullName = response['full_name'] as String? ?? "Field Volunteer";

      // Cache the name
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userNameKey, fullName);

      if (mounted) {
        setState(() {
          _userName = fullName;
        });
      }
    } catch (e) {
      // Silently fail - cached or default name will be used
      debugPrint('Failed to fetch user profile: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      color: Colors.white,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.emerald500, Colors.teal],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.monitor_heart_outlined,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "HillTrack",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.emerald600,
                      ),
                    ),
                    Text(
                      "Volunteer Portal",
                      style: TextStyle(fontSize: 12, color: AppColors.slate500),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // User Badge
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.emerald100.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.emerald200),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.emerald500,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Text(
                        "#V12345",
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.slate600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildNavItem(
                  "Data Entry",
                  Icons.medical_services_outlined,
                  'dataEntry',
                ),
                _buildNavItem(
                  "Credentials",
                  Icons.badge_outlined,
                  'credentials',
                ),
                _buildNavItem(
                  "Leaderboard",
                  Icons.emoji_events_outlined,
                  'leaderboard',
                ),
                _buildNavItem(
                  "AI Assistant",
                  Icons.psychology_outlined,
                  'aiAssistant',
                ),
                _buildNavItem(
                  "Emergency",
                  Icons.phone_in_talk_outlined,
                  'emergencyContacts',
                ),
              ],
            ),
          ),

          // Logout
          // Padding(
          //   padding: const EdgeInsets.all(16.0),
          //   child: _buildNavItem(
          //     "Logout",
          //     Icons.logout,
          //     'logout',
          //     isLogout: true,
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    String title,
    IconData icon,
    String id, {
    bool isLogout = false,
  }) {
    final isActive = widget.activeView == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLogout ? widget.onLogout : () => widget.onSelect(id),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: isActive && !isLogout
                  ? const LinearGradient(
                      colors: [AppColors.emerald500, Colors.teal],
                    )
                  : null,
              color: isLogout
                  ? Colors.red.withOpacity(0.1)
                  : (isActive ? null : AppColors.slate50),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isLogout
                      ? Colors.red
                      : (isActive ? Colors.white : AppColors.slate600),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isLogout
                        ? Colors.red
                        : (isActive ? Colors.white : AppColors.slate600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
