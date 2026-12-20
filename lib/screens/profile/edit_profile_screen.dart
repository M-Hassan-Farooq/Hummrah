import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/permission_helper.dart';
import '../../widgets/primary_button.dart';

/// Edit current user's profile information and profile photo.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _bioFocus = FocusNode();
  late String _gender;
  late String _initialSnapshot;
  String? _photoPath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileRepository>().currentUser;
    _nameController = TextEditingController(text: user.name);
    _emailController = TextEditingController(text: user.email);
    _phoneController = TextEditingController(text: user.phone);
    _bioController = TextEditingController(text: user.bio);
    _gender = user.gender;
    _photoPath = user.photoPath;
    _initialSnapshot = _currentSnapshot();
  }

  String _currentSnapshot() =>
      '${_nameController.text}|${_emailController.text}|${_phoneController.text}|$_gender|${_bioController.text}|$_photoPath';

  bool get _isDirty => _currentSnapshot() != _initialSnapshot;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _bioFocus.dispose();
    super.dispose();
  }

  Future<void> _handleBack() async {
    if (_isDirty) {
      final discard = await ConfirmDialog.confirmDiscard(context);
      if (!discard || !mounted) return;
    }
    Navigator.pop(context);
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.background,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;
    XFile? picked;
    try {
      picked = await _picker.pickImage(source: source, imageQuality: 90);
    } on PlatformException catch (e) {
      if (mounted) await PermissionHelper.handlePickerException(context, e, source);
      return;
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'Could not open the photo picker: $e');
      }
      return;
    }
    if (picked == null || !mounted) return;

    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop profile photo',
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: AppColors.onPrimary,
            cropStyle: CropStyle.circle,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop profile photo',
            cropStyle: CropStyle.circle,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );
      if (cropped != null && mounted) {
        setState(() => _photoPath = cropped.path);
      }
    } on PlatformException catch (e) {
      if (mounted) {
        setState(() => _photoPath = picked!.path);
        AppSnackbar.showInfo(
          context,
          'Photo selected, but the crop editor could not open: ${e.message ?? e.code}',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _photoPath = picked!.path);
        AppSnackbar.showInfo(
          context,
          'Photo selected without cropping. Restart the app to load the crop editor. ($e)',
        );
      }
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    final profileRepo = context.read<ProfileRepository>();
    profileRepo.updateProfile(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      gender: _gender,
      bio: _bioController.text,
      photoPath: _photoPath,
    );
    context.read<RideRepository>().updateCurrentUser(profileRepo.currentUser);

    setState(() => _isSaving = false);
    AppSnackbar.showSuccess(context, 'Profile updated successfully!');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoPath != null &&
        _photoPath!.isNotEmpty &&
        File(_photoPath!).existsSync();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _handleBack,
            tooltip: 'Back',
          ),
          title: const Text(
            AppStrings.editProfileTitle,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: DismissKeyboard(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.horizontalPadding,
                vertical: AppTheme.space16,
              ),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Semantics(
                          button: true,
                          label: 'Change profile photo',
                          child: GestureDetector(
                            onTap: _pickPhoto,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                          radius: 48,
                          backgroundColor: AppColors.primary,
                          backgroundImage:
                              hasPhoto ? FileImage(File(_photoPath!)) : null,
                          child: hasPhoto
                              ? null
                              : Text(
                                  _nameController.text.isNotEmpty
                                      ? _nameController.text[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: AppColors.onPrimary,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                        PositionedDirectional(
                          end: 0,
                          bottom: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: _pickPhoto,
                    child: const Text('Change Photo'),
                  ),
                ),
                const SizedBox(height: AppTheme.space16),

                CustomTextField(
                  controller: _nameController,
                  focusNode: _nameFocus,
                  nextFocusNode: _emailFocus,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  prefixIcon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: AppTheme.space16),

                CustomTextField(
                  controller: _emailController,
                  focusNode: _emailFocus,
                  nextFocusNode: _phoneFocus,
                  label: 'Email',
                  hint: 'you@example.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) {
                    final trimmed = (v ?? '').trim();
                    if (trimmed.isEmpty) return 'Email is required';
                    if (!trimmed.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.space16),

                CustomTextField(
                  controller: _phoneController,
                  focusNode: _phoneFocus,
                  nextFocusNode: _bioFocus,
                  label: 'Phone',
                  hint: '+92 300 1234567',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    return digits.length < 10 ? 'Enter a valid phone' : null;
                  },
                ),
                const SizedBox(height: AppTheme.space16),

                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(Icons.wc_rounded),
                  ),
                  child: Text(_gender),
                ),
                const SizedBox(height: AppTheme.space16),

                CustomTextField(
                  controller: _bioController,
                  focusNode: _bioFocus,
                  label: 'Bio',
                  hint: 'Tell others a bit about your commute...',
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: AppTheme.space24),

                PrimaryButton(
                  text: 'Save Changes',
                  isLoading: _isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    ),
    ),
    );
  }
}
