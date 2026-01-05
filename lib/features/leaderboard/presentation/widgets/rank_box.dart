import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class RankBox extends StatelessWidget {
  final int rank;

  const RankBox({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;

    if (rank == 1) {
      bg = Colors.amber.shade500;
      text = Colors.white;
    } else if (rank == 2) {
      bg = const Color(0xFF9CA3AF);
      text = Colors.white;
    } else if (rank == 3) {
      bg = Colors.orange.shade400;
      text = Colors.white;
    } else {
      bg = AppColors.slate200;
      text = AppColors.slate600;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        "$rank",
        style: TextStyle(
          color: text,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}
