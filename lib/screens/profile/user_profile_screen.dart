import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:image/image.dart' as img;
import '../../core/theme.dart';
import '../../core/api/api_client.dart';
import '../../routes/routes.dart';
import '../../services/user_api.dart';
import '../../services/auth_utils.dart';
import '../../services/profile_image_saver.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final UserApi _userApi = UserApi();

  bool _isLoading = true;
  bool _hasUnsavedChanges = false;
  bool _hasPendingImageChange = false;
  Uint8List? _pickedImageBytes;
  String? _pickedImageName;
  String? _profilePicUrl;
  String? _savedName;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  late final AnimationController _saveButtonAnimation;

  @override
  void initState() {
    super.initState();
    _saveButtonAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _nameController.addListener(_refreshUnsavedChanges);
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_refreshUnsavedChanges)
      ..dispose();
    _usernameController.dispose();
    _saveButtonAnimation.dispose();
    super.dispose();
  }

  void _refreshUnsavedChanges() {
    final hasChanges =
        _savedName != null &&
        (_nameController.text.trim() != _savedName || _hasPendingImageChange);
    if (hasChanges == _hasUnsavedChanges) return;

    _hasUnsavedChanges = hasChanges;
    if (hasChanges) {
      _saveButtonAnimation.repeat(reverse: true);
    } else {
      _saveButtonAnimation
        ..stop()
        ..value = 0;
    }
    if (mounted) setState(() {});
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null) {
        final pickedFile = result.files.single;
        final originalBytes = pickedFile.bytes;
        if (originalBytes == null) {
          throw Exception('Unable to read the selected image.');
        }

        final compressedBytes = await compute(
          _compressProfileImage,
          originalBytes,
        );
        final imageName = pickedFile.name.replaceFirst(RegExp(r'\.[^.]+$'), '');

        if (!mounted) return;
        setState(() {
          _pickedImageBytes = compressedBytes;
          _pickedImageName = '$imageName.jpg';
          _hasPendingImageChange = true;
          _profilePicUrl = null;
        });
        _refreshUnsavedChanges();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
      }
    }
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final profile = await _userApi.getProfile();
      _savedName = profile.name.trim();
      _nameController.text = profile.name;
      _usernameController.text = profile.username;
      if ((profile.profilePic ?? '').isNotEmpty) {
        _profilePicUrl = profile.profilePic;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Unable to load profile: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _downloadProfileImage() async {
    try {
      Uint8List bytes;
      var extension = 'jpg';
      if (_pickedImageBytes != null) {
        bytes = _pickedImageBytes!;
      } else {
        final profilePicUrl = _resolveProfilePicUrl(_profilePicUrl);
        if (profilePicUrl == null) {
          extension = 'png';
          final asset = await rootBundle.load('assets/img/profile_avatar.png');
          bytes = asset.buffer.asUint8List(
            asset.offsetInBytes,
            asset.lengthInBytes,
          );
        } else {
          final uri = Uri.tryParse(profilePicUrl);
          final urlExtension = uri?.pathSegments.last
              .split('.')
              .last
              .toLowerCase();
          if (urlExtension != null &&
              const {
                'jpg',
                'jpeg',
                'png',
                'webp',
                'gif',
              }.contains(urlExtension)) {
            extension = urlExtension == 'jpeg' ? 'jpg' : urlExtension;
          }
          final response = await ApiClient().raw.get<List<int>>(
            profilePicUrl,
            options: Options(responseType: ResponseType.bytes),
          );
          final responseBytes = response.data;
          if (responseBytes == null || responseBytes.isEmpty) {
            throw Exception('The profile photo could not be downloaded.');
          }
          bytes = Uint8List.fromList(responseBytes);
        }
      }

      final fileName = _profileImageFileName(extension);
      final saved = await saveProfileImage(bytes, fileName: fileName);
      if (!mounted || !saved) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo downloaded successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to download profile photo: $e')),
      );
    }
  }

  String _profileImageFileName(String extension) {
    final displayName = _nameController.text.trim();
    final safeName = displayName
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'[. ]+$'), '')
        .trim();
    return '${safeName.isEmpty ? 'profile_photo' : safeName}.$extension';
  }

  void _showProfileImage() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (dialogContext) {
        final screenSize = MediaQuery.sizeOf(dialogContext);
        final cardWidth = (screenSize.width - 48).clamp(0.0, 560.0);
        final imageHeight = (screenSize.height - 160).clamp(120.0, 600.0);
        var isDownloading = false;
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(24),
          child: Container(
            width: cardWidth,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 32,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_circle_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Profile photo',
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF1E293B),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    StatefulBuilder(
                      builder: (context, setDialogState) => IconButton(
                        tooltip: 'Download photo',
                        onPressed: isDownloading
                            ? null
                            : () async {
                                setDialogState(() => isDownloading = true);
                                await _downloadProfileImage();
                                if (dialogContext.mounted) {
                                  setDialogState(() => isDownloading = false);
                                }
                              },
                        icon: isDownloading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.download_rounded),
                        style: IconButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          fixedSize: const Size(40, 40),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Close image',
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        backgroundColor: const Color(0xFFF1F5F9),
                        fixedSize: const Size(40, 40),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: imageHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: _buildProfileImage(
                      width: cardWidth - 32,
                      height: imageHeight,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileImage({
    required double width,
    required double height,
    required BoxFit fit,
  }) {
    if (_pickedImageBytes != null) {
      return Image.memory(
        _pickedImageBytes!,
        width: width,
        height: height,
        fit: fit,
      );
    }

    final profilePicUrl = _resolveProfilePicUrl(_profilePicUrl);
    if (profilePicUrl != null) {
      return Image.network(
        profilePicUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stack) => Image.asset(
          'assets/img/profile_avatar.png',
          width: width,
          height: height,
          fit: fit,
        ),
      );
    }
    return Image.asset(
      'assets/img/profile_avatar.png',
      width: width,
      height: height,
      fit: fit,
    );
  }

  Future<void> _showChangePasswordDialog() async {
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ChangePasswordDialog(userApi: _userApi),
    );
    if (changed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Password changed successfully. Logging out...'),
        backgroundColor: Colors.green,
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    await AuthUtils.logout();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(
                  context,
                ).pushReplacementNamed(AppRoutes.dashboard),
                icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                label: Text(
                  'Back',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'User Profile',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'Update your account settings and preferences',
                    style: GoogleFonts.manrope(
                      color: const Color(0xFF64748B),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 2),
              AnimatedBuilder(
                animation: _saveButtonAnimation,
                builder: (context, child) => Transform.scale(
                  scale: _hasUnsavedChanges
                      ? 1 + (_saveButtonAnimation.value * 0.045)
                      : 1,
                  child: child,
                ),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save_rounded, size: 20),
                  label: Text(
                    'Save Changes',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6FED),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isLoading ? null : _saveProfile,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: _showProfileImage,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withValues(alpha: 0.1),
                              ),
                              child: ClipOval(
                                child: _buildProfileImage(
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: InkWell(
                              onTap: _pickImage,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            'Full Name',
                            _nameController,
                            Icons.person_outline_rounded,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _buildInputField(
                            'Username',
                            _usernameController,
                            Icons.alternate_email_rounded,
                            enabled: false,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Security Settings',
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              'Update your login credentials',
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: _showChangePasswordDialog,
                          icon: const Icon(Icons.lock_reset_rounded, size: 20),
                          label: Text(
                            'Change Password',
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF1F5F9),
                            foregroundColor: const Color(0xFF475569),
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool enabled = true,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          obscureText: isPassword,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: enabled ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: enabled
                ? const Color(0xFFF8FAFC)
                : const Color(0xFFF1F5F9),
            prefixIcon: Icon(icon, size: 20, color: const Color(0xFF64748B)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF2F6FED),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    Future<void> doSave() async {
      try {
        final name = _nameController.text.trim();

        final result = await _userApi.updateProfile(
          name: name,
          fileBytes: _pickedImageBytes,
          fileName: _pickedImageName,
        );

        if (mounted) {
          _savedName = result.name.trim();
          _nameController.text = result.name;
          _usernameController.text = result.username;

          // Update local storage so dashboard reflects changes
          await AuthUtils.setUserName(result.name);
          if (!mounted) return;
          if (result.profilePic != null && result.profilePic!.isNotEmpty) {
            await AuthUtils.setProfilePic(result.profilePic);
            if (!mounted) return;
            setState(() {
              _profilePicUrl = result.profilePic;
              _pickedImageBytes = null;
            });
          }
          _pickedImageName = null;
          _hasPendingImageChange = false;
          _refreshUnsavedChanges();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update profile: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }

    doSave();
  }

  String? _resolveProfilePicUrl(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = ApiClient().raw.options.baseUrl;
    if (trimmed.startsWith('/')) {
      return base + trimmed;
    }
    return '$base/$trimmed';
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({required this.userApi});

  final UserApi userApi;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  final _currentPassFocusNode = FocusNode();
  final _newPassFocusNode = FocusNode();
  final _confirmPassFocusNode = FocusNode();

  bool _isSubmitting = false;
  String? _dialogError;

  @override
  void dispose() {
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    _currentPassFocusNode.dispose();
    _newPassFocusNode.dispose();
    _confirmPassFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitPasswordChange() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_newPassController.text != _confirmPassController.text) {
      setState(() => _dialogError = 'Passwords do not match');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _dialogError = null;
    });

    try {
      await widget.userApi.updatePassword(
        currentPassword: _currentPassController.text.trim(),
        newPassword: _newPassController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _dialogError = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'Change Password',
        style: GoogleFonts.montserrat(
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_dialogError != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _dialogError!,
                          style: GoogleFonts.manrope(
                            color: Colors.red[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              _buildDialogField(
                'Current Password',
                _currentPassController,
                focusNode: _currentPassFocusNode,
                nextFocusNode: _newPassFocusNode,
              ),
              const SizedBox(height: 16),
              _buildDialogField(
                'New Password',
                _newPassController,
                focusNode: _newPassFocusNode,
                nextFocusNode: _confirmPassFocusNode,
              ),
              const SizedBox(height: 16),
              _buildDialogField(
                'Confirm New Password',
                _confirmPassController,
                focusNode: _confirmPassFocusNode,
                onDone: _submitPasswordChange,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: GoogleFonts.manrope(
              color: _isSubmitting ? Colors.grey : Colors.grey[600],
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitPasswordChange,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            minimumSize: const Size(120, 44),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Update Password',
                  style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
                ),
        ),
      ],
    );
  }

  Widget _buildDialogField(
    String label,
    TextEditingController controller, {
    required FocusNode focusNode,
    FocusNode? nextFocusNode,
    Future<void> Function()? onDone,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          obscureText: true,
          textInputAction: nextFocusNode == null
              ? TextInputAction.done
              : TextInputAction.next,
          onFieldSubmitted: (_) {
            if (nextFocusNode != null) {
              nextFocusNode.requestFocus();
            } else if (onDone != null) {
              onDone();
            } else {
              FocusScope.of(context).unfocus();
            }
          },
          style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          validator: (value) =>
              value == null || value.isEmpty ? 'Field required' : null,
        ),
      ],
    );
  }
}

Uint8List _compressProfileImage(Uint8List bytes) {
  const maxBytes = 2 * 1024 * 1024;
  final decodedImage = img.decodeImage(bytes);
  if (decodedImage == null) {
    throw const FormatException('The selected file is not a supported image.');
  }

  var image = img.bakeOrientation(decodedImage);
  final longestSide = image.width > image.height ? image.width : image.height;
  if (longestSide > 1600) {
    image = img.copyResize(
      image,
      width: image.width >= image.height ? 1600 : null,
      height: image.height > image.width ? 1600 : null,
    );
  }

  for (var quality = 85; quality >= 40; quality -= 5) {
    final compressed = img.encodeJpg(image, quality: quality);
    if (compressed.length < maxBytes) return compressed;
  }

  while (image.width > 256 || image.height > 256) {
    final width = (image.width * 0.8).round().clamp(1, image.width).toInt();
    final height = (image.height * 0.8).round().clamp(1, image.height).toInt();
    image = img.copyResize(image, width: width, height: height);
    final compressed = img.encodeJpg(image, quality: 40);
    if (compressed.length < maxBytes) return compressed;
  }

  throw Exception('Unable to compress the selected image below 2 MB.');
}
