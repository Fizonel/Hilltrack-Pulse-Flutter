import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/mock/mock_credential_data.dart';
import '../widgets/credentials_header.dart';
import '../widgets/credential_badge.dart';
import '../widgets/details_section.dart';
import '../widgets/footer_note.dart';

class CredentialsView extends StatelessWidget {
  const CredentialsView({super.key});

  @override
  Widget build(BuildContext context) {
    final credential = MockCredentialData.currentCredential;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 900),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CredentialsHeader(),
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    CredentialBadge(volunteerId: credential.volunteerId),
                    const SizedBox(height: 32),
                    DetailsSection(credential: credential),
                    const SizedBox(height: 24),
                    const FooterNote(),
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
