import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../widgets/discussion_shimmer.dart';
import '../../../../core/widgets/app_error_widget.dart';
import '../bloc/discussion_bloc.dart';
import '../bloc/discussion_event.dart';
import '../bloc/discussion_state.dart';
import '../widgets/discussion_card.dart';

class DiscussionsPage extends StatefulWidget {
  const DiscussionsPage({super.key});

  @override
  State<DiscussionsPage> createState() => _DiscussionsPageState();
}

class _DiscussionsPageState extends State<DiscussionsPage> {
  @override
  void initState() {
    super.initState();
    context.read<DiscussionBloc>().add(GetDiscussionsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Community', style: AppTextStyles.heading1),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                    onPressed: () => context.read<DiscussionBloc>().add(GetDiscussionsRequested()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: BlocConsumer<DiscussionBloc, DiscussionState>(
                listener: (context, state) {
                  if (state is DiscussionDeleteSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Discussion deleted successfully')),
                    );
                    context.read<DiscussionBloc>().add(RefreshDiscussionsRequested());
                  } else if (state is DiscussionError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message)),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is DiscussionLoading) {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: 3,
                      itemBuilder: (context, index) => const DiscussionShimmer(),
                    );
                  } else if (state is DiscussionLoaded) {
                    if (state.discussions.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.forum_outlined, size: 64, color: AppColors.textLight),
                              const SizedBox(height: 16),
                              Text(
                                'No discussions yet. Start one!',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async {
                        context.read<DiscussionBloc>().add(RefreshDiscussionsRequested());
                        await Future.delayed(const Duration(milliseconds: 500));
                      },
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        itemCount: state.discussions.length,
                        itemBuilder: (context, index) {
                          return DiscussionCard(discussion: state.discussions[index]);
                        },
                      ),
                    );
                  } else if (state is DiscussionError) {
                    // Make it scrollable so we can pull to refresh even on error
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async {
                         context.read<DiscussionBloc>().add(RefreshDiscussionsRequested());
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: AppErrorWidget(
                          message: state.message,
                          onRetry: () => context.read<DiscussionBloc>().add(RefreshDiscussionsRequested()),
                        ),
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
      // Redesigned FAB: Custom Container with premium styling and responsive width
      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha(40),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(30),
          child: InkWell(
            onTap: () => context.push('/create-discussion'),
            borderRadius: BorderRadius.circular(30),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_comment_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 12),
                  Text(
                    'New Discussion',
                    style: AppTextStyles.button.copyWith(
                      color: Colors.white,
                      fontSize: 15,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
