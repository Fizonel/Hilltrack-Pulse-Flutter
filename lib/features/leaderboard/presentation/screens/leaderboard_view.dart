import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/volunteer_model.dart';
import '../widgets/leaderboard_header.dart';
import '../widgets/podium_section.dart';
import '../widgets/rank_summary_card.dart';
import '../widgets/volunteer_list_item.dart';

// ============================================
// LEADERBOARD VIEW - Supabase Integration
// ============================================
// Displays volunteer rankings based on real patient submission counts
// Uses leaderboard_view from Supabase for optimized aggregation

class LeaderboardView extends StatefulWidget {
  const LeaderboardView({super.key});

  @override
  State<LeaderboardView> createState() => _LeaderboardViewState();
}

class _LeaderboardViewState extends State<LeaderboardView> {
  List<VolunteerModel> volunteers = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLeaderboardData();
  }

  // ============================================
  // LOAD LEADERBOARD DATA FROM SUPABASE
  // ============================================
  // Fetches volunteer rankings from database
  // Uses the leaderboard_view created in database_setup.sql
  // Why: Pre-aggregated view is faster than counting in Dart
  Future<void> _loadLeaderboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // ============================================
      // FETCH FROM LEADERBOARD VIEW
      // ============================================
      // leaderboard_view aggregates patient counts per volunteer
      // Already sorted by total_submissions DESC in the view definition
      // Columns: volunteer_id, volunteer_name, region, total_submissions, last_submission
      final response = await Supabase.instance.client
          .from('leaderboard_view')
          .select();

      if (mounted) {
        setState(() {
          // ============================================
          // CONVERT DATABASE RECORDS TO VOLUNTEER MODELS
          // ============================================
          // Transform Supabase JSON response into VolunteerModel objects
          // Why: Type-safe Dart objects for UI rendering
          volunteers = (response as List).map((record) {
            return VolunteerModel(
              id: record['volunteer_id'] as String,
              name: record['volunteer_name'] as String? ?? 'Unknown',
              region: record['region'] as String? ?? 'Unknown Region',
              submissions: record['total_submissions'] as int? ?? 0,
            );
          }).toList();

          _isLoading = false;
        });
      }
    } catch (e) {
      // ============================================
      // ERROR HANDLING
      // ============================================
      // Show error if database fetch fails
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load leaderboard: ${e.toString()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ============================================
    // GET CURRENT USER INFO
    // ============================================
    // Retrieve current authenticated user's ID to highlight their rank
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;

    // Find current user's position in leaderboard
    final currentUserIndex = volunteers.indexWhere(
      (v) => v.id == currentUserId,
    );
    final currentUserRank = currentUserIndex + 1; // +1 because index is 0-based
    final currentUserSubmissions = currentUserIndex != -1
        ? volunteers[currentUserIndex].submissions
        : 0;

    // ============================================
    // LOADING STATE
    // ============================================
    // Show spinner while fetching data from Supabase
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.emerald600),
      );
    }

    // ============================================
    // ERROR STATE
    // ============================================
    // Show error message if data fetch failed
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadLeaderboardData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald600,
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    // ============================================
    // LEADERBOARD UI
    // ============================================
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
            ],
          ),
          child: Column(
            children: [
              const LeaderboardHeader(),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // ============================================
                    // CURRENT USER RANK SUMMARY
                    // ============================================
                    // Shows current volunteer's rank and submission count
                    RankSummaryCard(
                      rank: currentUserRank,
                      totalSubmissions: currentUserSubmissions,
                    ),
                    const SizedBox(height: 24),

                    // ============================================
                    // TOP 3 PODIUM
                    // ============================================
                    // Visual podium display for top 3 volunteers
                    PodiumSection(topVolunteers: volunteers.take(3).toList()),
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 16),

                    // ============================================
                    // FULL LEADERBOARD LIST
                    // ============================================
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Full Leaderboard",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.slate800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // List all volunteers ranked by submissions
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: volunteers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final volunteer = volunteers[index];
                        final isCurrentUser = volunteer.id == currentUserId;
                        return VolunteerListItem(
                          rank: index + 1,
                          volunteer: volunteer,
                          isCurrentUser: isCurrentUser,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
