import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../bloc/discussion_bloc.dart';
import '../bloc/discussion_event.dart';
import '../bloc/discussion_state.dart';

class CreateDiscussionPage extends StatefulWidget {
  const CreateDiscussionPage({super.key});

  @override
  State<CreateDiscussionPage> createState() => _CreateDiscussionPageState();
}

class _CreateDiscussionPageState extends State<CreateDiscussionPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _categoryController = TextEditingController(text: 'General');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DiscussionBloc, DiscussionState>(
      listener: (context, state) {
        if (state is DiscussionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Discussion posted successfully!'),
              backgroundColor: AppColors.success,
            ),
          );
          // 1. Trigger list refresh immediately
          context.read<DiscussionBloc>().add(GetDiscussionsRequested());
          // 2. Return to list
          context.pop();
        } else if (state is DiscussionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('New Discussion'),
          centerTitle: true,
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Start a Conversation', style: AppTextStyles.heading2),
                  const SizedBox(height: 8),
                  Text(
                    'Share your thoughts or ask a question to the BookLoop community.',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 32),
                  
                  // Title Field (Editable & Validated)
                  CustomTextField(
                    controller: _titleController,
                    hintText: 'Discussion Title',
                    labelText: 'Topic Title',
                    prefixIcon: Icons.title_rounded,
                    textInputAction: TextInputAction.next,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Please enter a title';
                      if (val.length < 5) return 'Title is too short';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  // Category Field (Working)
                  CustomTextField(
                    controller: _categoryController,
                    hintText: 'e.g. Mystery, Fiction, General',
                    labelText: 'Genre / Category',
                    prefixIcon: Icons.category_rounded,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 20),
                  
                  // Content Field (Multi-line & Validated)
                  CustomTextField(
                    controller: _descController,
                    hintText: 'What\'s on your mind?',
                    labelText: 'Discussion Content',
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Content cannot be empty';
                      if (val.length < 10) return 'Please provide more details (min 10 chars)';
                      return null;
                    },
                  ),
                  const SizedBox(height: 40),
                  
                  // Submit Button (Interactive)
                  BlocBuilder<DiscussionBloc, DiscussionState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: 'Post Discussion',
                        isLoading: state is DiscussionLoading,
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            // Hide keyboard before submission
                            FocusScope.of(context).unfocus();
                            
                            context.read<DiscussionBloc>().add(
                              CreateDiscussionRequested(
                                title: _titleController.text.trim(),
                                description: _descController.text.trim(),
                                category: _categoryController.text.trim(),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
