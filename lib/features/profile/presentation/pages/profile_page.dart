import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../../../books/presentation/widgets/book_cover.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ProfileBloc>().add(FetchProfileDataRequested(authState.user.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is Authenticated) {
            final user = authState.user;
            return BlocBuilder<ProfileBloc, ProfileState>(
              builder: (context, profileState) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<ProfileBloc>().add(FetchProfileDataRequested(user.uid));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        // User Header
                        _buildUserHeader(context, user.name, user.email, user.photoUrl),
                        const SizedBox(height: 32),
                        
                        // Stats Row
                        _buildStatsRow(context, profileState),
                        const SizedBox(height: 40),
                        
                        // Saved Books Section
                        _buildSectionTitle(context, 'Saved Books'),
                        const SizedBox(height: 16),
                        _buildSavedBooksGrid(context, profileState),
                        
                        const SizedBox(height: 40),
                        // More settings
                        _buildSectionTitle(context, 'Account'),
                        const SizedBox(height: 12),
                        _buildListTile(
                          context, 
                          Icons.settings_outlined, 
                          'Settings', 
                          'Preferences and notifications',
                          onTap: () => context.push('/settings')
                        ),
                        _buildListTile(
                          context, 
                          Icons.logout, 
                          'Logout', 
                          'Sign out of your account',
                          isCritical: true,
                          onTap: () => _showLogoutDialog(context)
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context, String name, String email, String? photoUrl) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 2),
                ),
                child: CircleAvatar(
                  radius: 54,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: photoUrl != null && photoUrl.isNotEmpty
                      ? ClipOval(child: Image.network(photoUrl, fit: BoxFit.cover, width: 108, height: 108))
                      : Text(
                          name[0].toUpperCase(),
                          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, ProfileState state) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(context, state.savedBooks.length.toString(), 'Books Saved'),
          Container(width: 1, height: 40, color: AppColors.border.withValues(alpha: 0.5)),
          _buildStatItem(context, state.reviewsCount.toString(), 'Reviews'),
          Container(width: 1, height: 40, color: AppColors.border.withValues(alpha: 0.5)),
          _buildStatItem(context, '0', 'Reading'), // Placeholder for "Currently Reading"
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textLight,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        // Color inherited from theme
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildSavedBooksGrid(BuildContext context, ProfileState state) {
    if (state.status == ProfileStatus.loading && state.savedBooks.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(40.0),
        child: CircularProgressIndicator(),
      ));
    }
    
    if (state.savedBooks.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(Icons.bookmark_outline, size: 48, color: AppColors.textLight.withValues(alpha: 0.2)),
            const SizedBox(height: 16),
            const Text(
              'No saved books yet',
              style: TextStyle(color: AppColors.textLight, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Books you save will appear here.',
              style: TextStyle(color: AppColors.textLight.withValues(alpha: 0.6), fontSize: 12),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.savedBooks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (context, index) {
        final book = state.savedBooks[index];
        return GestureDetector(
          onTap: () => context.push('/book/${book.id}', extra: book),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BookCover(
                  imageUrl: book.coverImage,
                  title: book.title,
                  heroTag: 'book_cover_${book.id}',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              if (book.currentPage > 0) ...[
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: book.currentPage / book.totalPages,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 4,
                  ),
                ),
              ],
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textLight, fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, String subtitle, {VoidCallback? onTap, bool isCritical = false}) {
    final color = isCritical ? AppColors.error : AppColors.primary;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title, 
        style: TextStyle(
          fontWeight: FontWeight.bold, 
          fontSize: 15,
        )
      ),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: AppColors.textLight)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.border, size: 20),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out of BookLoop?'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textLight)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AuthBloc>().add(SignOutRequested());
              context.pop(); // Close dialog
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error, 
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
