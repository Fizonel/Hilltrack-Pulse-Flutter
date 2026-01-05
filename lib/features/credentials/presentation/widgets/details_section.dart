import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import 'detail_card.dart';
import 'status_banner.dart';
import '../../data/models/credential_model.dart';

class DetailsSection extends StatelessWidget {
  final CredentialModel credential;

  const DetailsSection({super.key, required this.credential});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final double itemWidth = constraints.maxWidth < 400
                ? double.infinity
                : 200;

            if (constraints.maxWidth < 400) {
              return Column(
                children: [
                  DetailCard(
                    icon: Icons.business,
                    iconColor: Colors.blue.shade600,
                    label: "Organization",
                    value: credential.organization,
                  ),
                  const SizedBox(height: 12),
                  DetailCard(
                    icon: Icons.calendar_today,
                    iconColor: Colors.purple.shade600,
                    label: "Issue Date",
                    value: credential.issueDate,
                  ),
                  const SizedBox(height: 12),
                  DetailCard(
                    icon: Icons.event_available,
                    iconColor: Colors.orange.shade600,
                    label: "Expiry Date",
                    value: credential.expiryDate,
                  ),
                  const SizedBox(height: 12),
                  DetailCard(
                    icon: Icons.map,
                    iconColor: AppColors.emerald600,
                    label: "Region",
                    value: credential.authorizedRegion,
                  ),
                ],
              );
            }

            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: itemWidth,
                  child: DetailCard(
                    icon: Icons.business,
                    iconColor: Colors.blue.shade600,
                    label: "Organization",
                    value: credential.organization,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: DetailCard(
                    icon: Icons.calendar_today,
                    iconColor: Colors.purple.shade600,
                    label: "Issue Date",
                    value: credential.issueDate,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: DetailCard(
                    icon: Icons.event_available,
                    iconColor: Colors.orange.shade600,
                    label: "Expiry Date",
                    value: credential.expiryDate,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: DetailCard(
                    icon: Icons.map,
                    iconColor: AppColors.emerald600,
                    label: "Region",
                    value: credential.authorizedRegion,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        const StatusBanner(),
      ],
    );
  }
}
