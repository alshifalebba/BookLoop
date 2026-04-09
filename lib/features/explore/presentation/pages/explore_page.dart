import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../home/presentation/widgets/book_shimmer.dart';
import '../../../../core/widgets/app_error_widget.dart';
import '../bloc/explore_bloc.dart';
import '../bloc/explore_event.dart';
import '../bloc/explore_state.dart';
import '../widgets/book_list_item.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _searchController = TextEditingController();
  final List<String> _categories = ['Fiction', 'History', 'Science', 'Malayalam'];
  String _activeCategory = '';

  @override
  void initState() {
    super.initState();
    // Start with a default view
    context.read<ExploreBloc>().add(const CategoryFilterChanged('Fiction'));
    _activeCategory = 'Fiction';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            // ─── Header ───
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Explore', style: AppTextStyles.heading1),
            ),
            const SizedBox(height: 20),

            // ─── Search Bar ───
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CustomTextField(
                controller: _searchController,
                hintText: 'Search books or authors...',
                prefixIcon: Icons.search_rounded,
                onSubmitted: (query) {
                  setState(() => _activeCategory = '');
                  context.read<ExploreBloc>().add(SearchBooksRequested(query));
                },
              ),
            ),
            const SizedBox(height: 16),

            // ─── Categories ───
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isActive = _activeCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isActive,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _activeCategory = cat);
                          context.read<ExploreBloc>().add(CategoryFilterChanged(cat));
                          _searchController.clear();
                        }
                      },
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isActive ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      backgroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isActive ? AppColors.primary : AppColors.divider,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // ─── Results ───
            Expanded(
              child: BlocConsumer<ExploreBloc, ExploreState>(
                listener: (context, state) {
                  if (state is ExploreLoaded && state.books.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Book not found. Try a different search!'),
                        backgroundColor: AppColors.error,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is ExploreLoading) {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: 5,
                      itemBuilder: (context, index) => const BookShimmer(isList: true),
                    );
                  } else if (state is ExploreLoaded) {
                    if (state.books.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off_rounded, size: 64, color: AppColors.textLight),
                              const SizedBox(height: 16),
                              Text(
                                'No books found for this search.',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: state.books.length,
                      itemBuilder: (context, index) {
                        return BookListItem(book: state.books[index]);
                      },
                    );
                  } else if (state is ExploreError) {
                    return AppErrorWidget(
                      message: state.message,
                      onRetry: () {
                        if (_activeCategory.isNotEmpty) {
                          context.read<ExploreBloc>().add(CategoryFilterChanged(_activeCategory));
                        } else {
                          context.read<ExploreBloc>().add(SearchBooksRequested(_searchController.text));
                        }
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
