import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    String initialName = '';

    if (authState is Authenticated) {
      initialName = authState.user.name;
    }

    _nameController = TextEditingController(text: initialName);
    _bioController = TextEditingController(text: '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state.status == ProfileStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully!')),
            );
            // Refresh Auth state to update global user info
            context.read<AuthBloc>().add(AuthCheckRequested());
            context.pop();
          } else if (state.status == ProfileStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage.isEmpty ? 'Update failed' : state.errorMessage)),
            );
          }
        },
        builder: (context, profileState) {
          return BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              if (authState is Authenticated) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Image Section
                        Center(
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 60,
                                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                backgroundImage: authState.user.photoUrl != null && authState.user.photoUrl!.isNotEmpty
                                    ? NetworkImage(authState.user.photoUrl!)
                                    : null,
                                child: authState.user.photoUrl == null || authState.user.photoUrl!.isEmpty
                                    ? Text(
                                        authState.user.name[0].toUpperCase(),
                                        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.primary),
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () => _pickImage(authState.user.uid),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                  ),
                                ),
                              ),
                              if (profileState.status == ProfileStatus.loading)
                                const Positioned.fill(
                                  child: Center(
                                    child: CircularProgressIndicator(color: AppColors.primary),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        _buildSectionTitle(context, 'Basic Information'),
                        const SizedBox(height: 24),
                        
                        // Name Field
                        _buildLabel('Full Name'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _nameController,
                          decoration: _inputDecoration('Enter your name', Icons.person_outline),
                          validator: (value) => value == null || value.isEmpty ? 'Please enter your name' : null,
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Bio Field
                        _buildLabel('Bio'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _bioController,
                          maxLines: 4,
                          decoration: _inputDecoration('Tell the community about yourself...', Icons.edit_note),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Email (ReadOnly)
                        _buildLabel('Email Address'),
                        const SizedBox(height: 8),
                        TextFormField(
                          initialValue: authState.user.email,
                          readOnly: true,
                          enabled: false,
                          decoration: _inputDecoration('', Icons.email_outlined).copyWith(
                            fillColor: isDark ? AppColors.surfaceDark.withValues(alpha: 0.5) : AppColors.background,
                          ),
                        ),
                        const SizedBox(height: 48),
                        
                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: profileState.status == ProfileStatus.loading
                                ? null
                                : () => _saveProfile(authState.user.uid),
                            child: profileState.status == ProfileStatus.loading
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text('Save Changes'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          );
        },
      ),
    );
  }

  void _saveProfile(String userId) {
    if (_formKey.currentState!.validate()) {
      context.read<ProfileBloc>().add(UpdateProfileRequested(
        userId: userId,
        name: _nameController.text.trim(),
        bio: _bioController.text.trim(),
      ));
    }
  }

  Future<void> _pickImage(String userId) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70, // Compress for faster upload
    );

    if (image != null) {
      if (!mounted) return;
      context.read<ProfileBloc>().add(UpdateProfileImageRequested(
        userId: userId,
        imageFile: File(image.path),
      ));
    }
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 20),
      fillColor: isDark ? AppColors.surfaceDark : Colors.white,
    );
  }
}
