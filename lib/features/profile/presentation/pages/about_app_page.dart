import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('About App'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Logo placeholder
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(50),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text('BookLoop', style: AppTextStyles.heading1),
            const SizedBox(height: 8),
            Text('Version 1.0.0', style: AppTextStyles.caption),
            const SizedBox(height: 40),
            _buildAboutCard(
              'Our Purpose',
              'BookLoop is designed to be the ultimate companion for modern readers and writers. We aim to close the loop between discovery and discussion.',
            ),
            const SizedBox(height: 16),
            _buildAboutCard(
              'Community',
              'A curated space for book lovers in Kerala and beyond. We prioritize regional literature (Malayalam Picks) alongside global bestsellers.',
            ),
            const SizedBox(height: 16),
            _buildAboutCard(
              'Development',
              'Built with ❤️ by AlShifa  . Powered by Flutter, Firebase, and a passion for literature.',
            ),
            const SizedBox(height: 40),
            Text('© 2026 AlShifa', style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutCard(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
