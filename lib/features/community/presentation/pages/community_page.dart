import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../books/presentation/widgets/book_cover.dart';
import '../bloc/community_bloc.dart';
import '../bloc/community_event.dart';
import '../bloc/community_state.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/entities/community_entity.dart';
import 'package:intl/intl.dart';

import 'package:go_router/go_router.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Fetch initial data
    context.read<CommunityBloc>().add(FetchActivitiesRequested());
    context.read<CommunityBloc>().add(FetchCommunitiesRequested());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Community'),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textLight,
            tabs: const [
              Tab(text: 'Feed'),
              Tab(text: 'Communities'),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () {
                if (_tabController.index == 0) {
                  context.read<CommunityBloc>().add(FetchActivitiesRequested());
                } else {
                  context.read<CommunityBloc>().add(FetchCommunitiesRequested());
                }
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildFeedTab(),
            _buildCommunitiesTab(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push('/create-community'),
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFeedTab() {
    return BlocBuilder<CommunityBloc, CommunityState>(
      builder: (context, state) {
        if (state.status == CommunityStatus.loading && state.activities.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        } else if (state.status == CommunityStatus.error && state.activities.isEmpty) {
          return _buildErrorState(context, state.errorMessage ?? 'Failed to load feed', true);
        }

        if (state.activities.isEmpty) {
          return const Center(child: Text('No community activity yet. Be the first!'));
        }

        return RefreshIndicator(
          onRefresh: () async => context.read<CommunityBloc>().add(FetchActivitiesRequested()),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: state.activities.length,
            itemBuilder: (context, index) {
              return ActivityCard(activity: state.activities[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildCommunitiesTab() {
    return BlocBuilder<CommunityBloc, CommunityState>(
      builder: (context, state) {
        if (state.status == CommunityStatus.loading && state.communities.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        } else if (state.status == CommunityStatus.error && state.communities.isEmpty) {
          return _buildErrorState(context, state.errorMessage ?? 'Failed to load communities', false);
        }

        if (state.communities.isEmpty) {
          return const Center(child: Text('No communities found. Create one!'));
        }

        return RefreshIndicator(
          onRefresh: () async => context.read<CommunityBloc>().add(FetchCommunitiesRequested()),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: state.communities.length,
            itemBuilder: (context, index) {
              final community = state.communities[index];
              return CommunityCard(community: community);
            },
          ),
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, String message, bool isFeed) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: 16),
          Text(message),
          TextButton(
            onPressed: () => context.read<CommunityBloc>().add(
              isFeed ? FetchActivitiesRequested() : FetchCommunitiesRequested()
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class CommunityCard extends StatelessWidget {
  final CommunityEntity community;
  const CommunityCard({super.key, required this.community});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (community.coverImage != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.network(
                community.coverImage!,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      community.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        community.category,
                        style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  community.description,
                  style: TextStyle(color: AppColors.textLight, fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityCard extends StatelessWidget {
  final ActivityEntity activity;

  const ActivityCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: User Info
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage: activity.userPhotoUrl != null && activity.userPhotoUrl!.isNotEmpty
                    ? NetworkImage(activity.userPhotoUrl!)
                    : null,
                child: activity.userPhotoUrl == null || activity.userPhotoUrl!.isEmpty
                    ? Text(activity.userName[0].toUpperCase(), style: const TextStyle(color: AppColors.primary))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                        children: [
                          TextSpan(
                            text: activity.userName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: _getActivityActionText(activity.type)),
                        ],
                      ),
                    ),
                    Text(
                      _formatTimestamp(activity.timestamp),
                      style: TextStyle(color: AppColors.textLight, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Content: Book Info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 60,
                height: 90,
                child: BookCover(
                  imageUrl: activity.bookCover,
                  title: activity.bookTitle,
                  borderRadius: 8,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.bookTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    _buildActivitySpecificData(context, activity),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getActivityActionText(ActivityType type) {
    switch (type) {
      case ActivityType.review: return ' shared a review';
      case ActivityType.save: return ' added a book to their library';
      case ActivityType.progress: return ' is reading';
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return DateFormat('MMM d').format(timestamp);
  }

  Widget _buildActivitySpecificData(BuildContext context, ActivityEntity activity) {
    if (activity.type == ActivityType.review && activity.value != null) {
      return Row(
        children: List.generate(5, (index) {
          return Icon(
            index < activity.value! ? Icons.star : Icons.star_border,
            color: AppColors.accent,
            size: 16,
          );
        }),
      );
    } else if (activity.type == ActivityType.progress && activity.value != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: activity.value! / 100,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${activity.value!.toInt()}% completed',
            style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
