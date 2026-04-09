import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/discussion_entity.dart';
import '../bloc/comment_bloc.dart';
import '../bloc/comment_event.dart';
import '../bloc/comment_state.dart';
import '../bloc/discussion_bloc.dart';
import '../bloc/discussion_event.dart';
import '../bloc/discussion_state.dart';
import '../../../../core/di/injection_container.dart';

class DiscussionDetailsPage extends StatefulWidget {
  final DiscussionEntity discussion;

  const DiscussionDetailsPage({super.key, required this.discussion});

  @override
  State<DiscussionDetailsPage> createState() => _DiscussionDetailsPageState();
}

class _DiscussionDetailsPageState extends State<DiscussionDetailsPage> {
  final _commentController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<CommentBloc>()..add(LoadComments(widget.discussion.id)),
      child: BlocListener<DiscussionBloc, DiscussionState>(
        listener: (context, state) {
          if (state is DiscussionDeleteSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Discussion deleted successfully')),
            );
            context.read<DiscussionBloc>().add(RefreshDiscussionsRequested());
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/discussions');
            }
          } else if (state is DiscussionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Discussion'),
            centerTitle: true,
            elevation: 0,
            actions: [
              if (FirebaseAuth.instance.currentUser?.uid == widget.discussion.authorId)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Delete Discussion'),
                        content: const Text('Are you sure you want to delete this discussion? This action cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              context.read<DiscussionBloc>().add(DeleteDiscussionRequested(widget.discussion.id));
                            },
                            style: TextButton.styleFrom(foregroundColor: AppColors.error),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    context.read<CommentBloc>().add(RefreshCommentsRequested(widget.discussion.id));
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: _scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ─── Discussion Header ───
                        _buildDiscussionHeader(),

                        // ─── Comments Section ───
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Divider(),
                              const SizedBox(height: 16),
                              Text('Interaction Room', style: AppTextStyles.heading2),
                              const SizedBox(height: 24),
                              _buildCommentsList(),
                              const SizedBox(height: 100), // Spacing for bottom input
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _buildCommentInput(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiscussionHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.discussion.category ?? 'General',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(widget.discussion.title, style: AppTextStyles.heading1),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.secondary,
                radius: 20,
                child: Text(
                  widget.discussion.authorName[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.discussion.authorName,
                    style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    DateFormat('MMMM d, yyyy').format(widget.discussion.createdAt),
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textLight),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            widget.discussion.description,
            style: AppTextStyles.bodyLarge.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsList() {
    return BlocBuilder<CommentBloc, CommentState>(
      builder: (context, state) {
        if (state is CommentLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is CommentLoaded) {
          if (state.comments.isEmpty) {
            return Center(
              child: Column(
                children: [
                  Icon(Icons.speaker_notes_off_outlined, size: 48, color: AppColors.textLight),
                  const SizedBox(height: 12),
                  Text(
                    'No replies yet. Be the first to share your thoughts!',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textLight),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.comments.length,
            itemBuilder: (context, index) {
              final comment = state.comments[index];
              return _CommentTile(comment: comment);
            },
          );
        } else if (state is CommentError) {
          return Text(state.message, style: const TextStyle(color: AppColors.error));
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: _commentController,
                hintText: 'Add a reply...',
              ),
            ),
            const SizedBox(width: 12),
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  final text = _commentController.text.trim();
                  if (text.isNotEmpty) {
                    context.read<CommentBloc>().add(
                          AddCommentRequested(
                            discussionId: widget.discussion.id,
                            message: text,
                          ),
                        );
                    _commentController.clear();
                    FocusScope.of(context).unfocus();
                  }
                },
                icon: const Icon(Icons.send_rounded, color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final dynamic comment;
  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.secondaryLight,
            radius: 18,
            child: Text(
              comment.username[0].toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      comment.username,
                      style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      DateFormat('MMM d, hh:mm a').format(comment.createdAt),
                      style: AppTextStyles.caption.copyWith(color: AppColors.textLight),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.message,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
