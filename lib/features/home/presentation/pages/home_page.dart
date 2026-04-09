import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_error_widget.dart';
import '../../../../core/widgets/fade_in_animation.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/discover_carousel.dart';
import '../widgets/book_shimmer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Default trigger for discover books
    context.read<HomeBloc>().add(const LoadDiscoverBooks());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<HomeBloc>().add(RefreshHome());
            // Wait briefly to show animation, actual data loads through bloc state
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Header ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome Back,', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text('Happy Reading!', style: AppTextStyles.heading1),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ─── Search Bar (Visual Only for Home) ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () => context.go('/explore'),
                    child: Hero(
                      tag: 'search-bar',
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(5),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search_rounded, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Text(
                              'Search books, authors...',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                BlocBuilder<HomeBloc, HomeState>(
                  builder: (context, state) {
                    if (state is HomeLoading) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader('Discover', () {}),
                          const SizedBox(height: 20),
                          _buildShimmerList(),
                          const SizedBox(height: 40),
                          _buildSectionHeader('Malayalam Picks', () {}),
                          const SizedBox(height: 20),
                          _buildShimmerList(),
                        ],
                      );
                    } else if (state is HomeLoaded) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ─── Discover Section ───
                          FadeInAnimation(
                            delay: const Duration(milliseconds: 600),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionHeader(
                                  'Discover',
                                  () => context.push('/see-all', extra: {
                                    'title': 'Discoveries',
                                    'books': state.discoverBooks,
                                  }),
                                ),
                                const SizedBox(height: 20),
                                DiscoverCarousel(books: state.discoverBooks),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),

                          // ─── Malayalam Section ───
                          FadeInAnimation(
                            delay: const Duration(milliseconds: 800),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionHeader(
                                  'Malayalam Picks',
                                  () => context.push('/see-all', extra: {
                                    'title': 'Malayalam Picks',
                                    'books': state.malayalamBooks,
                                  }),
                                ),
                                const SizedBox(height: 20),
                                state.malayalamBooks.isEmpty
                                    ? _buildEmptySection('No regional books found yet.')
                                    : DiscoverCarousel(books: state.malayalamBooks),
                              ],
                            ),
                          ),
                        ],
                      );
                    } else if (state is HomeError) {
                      return SizedBox(
                        height: 400,
                        child: AppErrorWidget(
                          message: state.message,
                          onRetry: () {
                            context.read<HomeBloc>().add(const LoadDiscoverBooks());
                          },
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),

                const SizedBox(height: 40),

                // ─── Community Section Placeholder ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Recent Discussions', style: AppTextStyles.heading2),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () => context.go('/discussions'),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryLight.withAlpha(100),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.secondary.withAlpha(50),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.forum_outlined,
                            size: 40,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Join the conversation!',
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'See what other readers are saying about latest releases.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.heading2),
          GestureDetector(
            onTap: onTap,
            child: Text(
              'See all',
              style: AppTextStyles.link.copyWith(
                fontSize: 14,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySection(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider.withAlpha(50)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_stories_rounded, color: AppColors.textLight.withAlpha(100), size: 32),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textLight),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return SizedBox(
      height: 260,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 3,
        itemBuilder: (context, index) => const BookShimmer(),
      ),
    );
  }
}
