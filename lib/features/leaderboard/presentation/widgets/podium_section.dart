import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/volunteer_model.dart';

class PodiumSection extends StatelessWidget {
  final List<VolunteerModel> topVolunteers;

  const PodiumSection({super.key, required this.topVolunteers});

  @override
  Widget build(BuildContext context) {
    if (topVolunteers.length < 3) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _PodiumStep(
          volunteer: topVolunteers[1],
          rank: 2,
          height: 100,
          color: const Color(0xFF9CA3AF),
        ),
        const SizedBox(width: 8),
        _PodiumStep(
          volunteer: topVolunteers[0],
          rank: 1,
          height: 140,
          color: Colors.amber.shade500,
        ),
        const SizedBox(width: 8),
        _PodiumStep(
          volunteer: topVolunteers[2],
          rank: 3,
          height: 80,
          color: Colors.orange.shade400,
        ),
      ],
    );
  }
}

class _PodiumStep extends StatelessWidget {
  final VolunteerModel volunteer;
  final int rank;
  final double height;
  final Color color;

  const _PodiumStep({
    required this.volunteer,
    required this.rank,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 30),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  "$rank",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: color,
                  ),
                ),
              ),
            ),
          ],
        ),
        Container(
          width: 80,
          height: height,
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              "${volunteer.submissions}",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 80,
          child: Text(
            volunteer.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.slate700,
            ),
          ),
        ),
        // Text(
        //   volunteer.id,
        //   style: const TextStyle(fontSize: 10, color: AppColors.slate500),
        // ),
      ],
    );
  }
}
