import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class SecurityPrivacyPage extends StatelessWidget {
  const SecurityPrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Security & Privacy'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildInfoCard(
            'Account Security',
            'Your data is protected using industry-standard Firebase security protocols. We use end-to-end encryption for sensitive identifiers.',
            Icons.security_rounded,
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Safe Password Practices',
            'We recommend using a unique password for BookLoop. Never share your login credentials with anyone.',
            Icons.lock_person_rounded,
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Privacy Note',
            'Your profile visibility is restricted to the community. We never sell your personal data to third parties.',
            Icons.visibility_off_rounded,
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Community Guidelines',
            'Please be respectful in discussions. We maintain a zero-tolerance policy for hate speech or harassment.',
            Icons.people_alt_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String content, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(10),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(title, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(content, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
