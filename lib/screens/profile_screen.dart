import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  final String? fullName;
  final String? email;
  final String? role;

  const ProfileScreen({super.key, this.fullName, this.email, this.role});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _jobIdController;
  late TextEditingController _departmentController; // New

  String _currentRole = 'Employee';
  String? _profilePictureBase64;

  bool _isLoading = true;
  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.fullName);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController();
    _jobIdController = TextEditingController();
    _departmentController = TextEditingController(); // New
    _currentRole = widget.role ?? 'Employee';
    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    final data = await ApiService.getProfile();
    if (data != null && mounted) {
      setState(() {
        _nameController.text = data['fullName'] ?? widget.fullName ?? '';
        _emailController.text = data['email'] ?? widget.email ?? '';
        _phoneController.text = data['phoneNumber'] ?? '';
        _jobIdController.text = data['jobId'] ?? '';
        _departmentController.text = data['department'] ?? ''; // New
        _currentRole = data['role'] ?? widget.role ?? 'Employee';
        _profilePictureBase64 = data['profilePicture'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      final base64String = base64Encode(bytes);
      setState(() {
        _profilePictureBase64 = base64String;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final success = await ApiService.updateProfile({
      'fullName': _nameController.text,
      'email': _emailController.text,
      'phoneNumber': _phoneController.text,
      'jobId': _jobIdController.text,
      'department': _departmentController.text, // New
      'profilePicture': _profilePictureBase64,
    });

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Data saved successfully' : 'Failed to save data',
          ),
          backgroundColor: success ? HSETheme.primaryGreen : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;
    if (_profilePictureBase64 != null && _profilePictureBase64!.isNotEmpty) {
      try {
        imageProvider = MemoryImage(base64Decode(_profilePictureBase64!));
      } catch (e) {
        // Fallback
      }
    }

    return GradientScaffold(
      title: 'Profile',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: HSETheme.primaryGreen,
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey[200],
                            backgroundImage: imageProvider,
                            child: imageProvider == null
                                ? const Icon(
                                    Icons.person,
                                    size: 60,
                                    color: HSETheme.primaryGreen,
                                  )
                                : null,
                          ),
                        ),
                        InkWell(
                          onTap: _pickImage,
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: HSETheme.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _nameController.text,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '$_currentRole - ${_departmentController.text.isNotEmpty ? _departmentController.text : "Department not set"}',
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 32),

                    GlassTextField(
                      hint: 'Full Name',
                      icon: Icons.person_outline,
                      controller: _nameController,
                    ),
                    GlassTextField(
                      hint: 'Department',
                      icon: Icons.business, // Department Icon
                      controller: _departmentController,
                    ),
                    GlassTextField(
                      hint: 'Email',
                      icon: Icons.email_outlined,
                      controller: _emailController,
                      readOnly: true,
                    ),
                    GlassTextField(
                      hint: 'Employee ID',
                      icon: Icons.badge_outlined,
                      controller: _jobIdController,
                    ),
                    GlassTextField(
                      hint: 'Mobile Number',
                      icon: Icons.phone_outlined,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: 32),
                    _isSaving
                        ? const CircularProgressIndicator()
                        : GradientButton(
                            text: 'Save Changes',
                            onPressed: _saveProfile,
                            icon: Icons.save_outlined,
                          ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/',
                          (route) => false,
                        );
                      },
                      child: const Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
