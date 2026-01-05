import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/volunteer_model.dart';
import 'rank_box.dart';

class VolunteerListItem extends StatelessWidget {
  final int rank;
  final VolunteerModel volunteer;
  final bool isCurrentUser;

  const VolunteerListItem({
    super.key,
    required this.rank,
    required this.volunteer,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor = isCurrentUser
        ? AppColors.emerald500
        : AppColors.slate50;
    final Color borderColor = isCurrentUser
        ? AppColors.emerald300
        : AppColors.slate200;
    final List<BoxShadow> shadows = isCurrentUser
        ? [
            BoxShadow(
              color: AppColors.emerald200.withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ]
        : [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
        boxShadow: shadows,
      ),
      child: Row(
        children: [
          RankBox(rank: rank),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isCurrentUser ? Colors.white : AppColors.emerald100,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    Icons.person,
                    color: isCurrentUser
                        ? AppColors.emerald600
                        : AppColors.emerald800,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              volunteer.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isCurrentUser
                                    ? Colors.white
                                    : AppColors.slate800,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCurrentUser) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                "YOU",
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.emerald600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Text(
                      //   "${volunteer.id} • ${volunteer.region}",
                      //   style: TextStyle(
                      //     fontSize: 13,
                      //     color: isCurrentUser
                      //         ? Colors.white70
                      //         : AppColors.slate500,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                "${volunteer.submissions}",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isCurrentUser ? Colors.white : AppColors.slate800,
                ),
              ),
              Text(
                "submissions",
                style: TextStyle(
                  fontSize: 11,
                  color: isCurrentUser ? Colors.white70 : AppColors.slate500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
