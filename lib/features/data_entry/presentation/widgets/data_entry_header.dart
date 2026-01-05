import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class DataEntryHeader extends StatelessWidget {
  final bool isOfflineMode;
  final ValueChanged<bool> onOfflineModeChanged;

  const DataEntryHeader({
    super.key,
    required this.isOfflineMode,
    required this.onOfflineModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Patient Data Entry",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate800,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isOfflineMode ? Icons.cloud_off : Icons.cloud_queue,
                      size: 16,
                      color: isOfflineMode
                          ? Colors.orange
                          : AppColors.emerald600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isOfflineMode ? "Working Offline" : "Connected to Server",
                      style: TextStyle(
                        color: isOfflineMode
                            ? Colors.orange
                            : AppColors.emerald600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                const Text("Offline Mode"),
                Switch(
                  value: isOfflineMode,
                  onChanged: onOfflineModeChanged,
                  activeColor: Colors.orange,
                  inactiveTrackColor: const Color.fromARGB(255, 215, 211, 211),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
