import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/connectivity_service.dart';
import '../../utils/formatters.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/map_placeholder.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/image_upload_card.dart';
import '../../data/supabase_service.dart';
import 'my_rides_screen.dart';

/// Driver form for posting a new carpool ride.
class OfferRideScreen extends StatefulWidget {
  const OfferRideScreen({super.key});

  @override
  State<OfferRideScreen> createState() => _OfferRideScreenState();
}

class _OfferRideScreenState extends State<OfferRideScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();
  final _fromFocus = FocusNode();
  final _toFocus = FocusNode();
  final _priceFocus = FocusNode();
  final _notesFocus = FocusNode();

  DateTime? _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay? _selectedTime = const TimeOfDay(hour: 8, minute: 30);
  int _seats = 3;
  bool _showDateError = false;
  bool _showTimeError = false;
  bool _womenOnly = false;
  bool _isSubmitting = false;
  String? _licensePhotoPath;
  bool _isSavingLicense = false;
  bool _hasSavedLicense = false;

  @override
  void initState() {
    super.initState();
    _licensePhotoPath = SupabaseService.currentUserLicensePath;
    _hasSavedLicense = _licensePhotoPath != null;
  }

  Future<void> _saveLicense() async {
    final path = _licensePhotoPath;
    final user = SupabaseService.currentAuthUser;
    if (path == null || user == null) return;

    setState(() => _isSavingLicense = true);
    try {
      final extension = path.split('.').last;
      final storagePath = '${user.id}/license.$extension';
      await SupabaseService.uploadPrivateFile(
        bucket: 'licenses',
        storagePath: storagePath,
        localPath: path,
      );
      await SupabaseService.saveCurrentUserLicense(storagePath);
      if (!mounted) return;
      setState(() {
        _licensePhotoPath = storagePath;
        _hasSavedLicense = true;
      });
      AppSnackbar.showSuccess(context, 'License saved. You can now offer a ride.');
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _isSavingLicense = false);
    }
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    _fromFocus.dispose();
    _toFocus.dispose();
    _priceFocus.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _showDateError = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 8, minute: 30),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _showTimeError = false;
      });
    }
  }

  Future<void> _handlePostRide() async {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;

    setState(() {
      _showDateError = _selectedDate == null;
      _showTimeError = _selectedTime == null;
    });

    if (!isFormValid || _selectedDate == null || _selectedTime == null) {
      return;
    }

    if (context.read<ConnectivityService>().isOffline) {
      AppSnackbar.showError(context, AppStrings.offlineActionBlocked);
      return;
    }

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;

    final dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final price = int.parse(_priceController.text.trim());

    try {
      await context.read<RideRepository>().postRide(
          from: _fromController.text.trim(),
          to: _toController.text.trim(),
          dateTime: dateTime,
          totalSeats: _seats,
          pricePerSeat: price,
          notes: _notesController.text.trim(),
          womenOnly: _womenOnly,
        );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      AppSnackbar.showError(context, 'Could not save ride: $e');
      return;
    }

    // Reset form for the next ride post
    _formKey.currentState?.reset();
    _fromController.clear();
    _toController.clear();
    _priceController.clear();
    _notesController.clear();
    setState(() {
      _isSubmitting = false;
      _selectedDate = DateTime.now().add(const Duration(days: 1));
      _selectedTime = const TimeOfDay(hour: 8, minute: 30);
      _seats = 3;
      _showDateError = false;
      _showTimeError = false;
      _womenOnly = false;
    });

    AppSnackbar.showSuccess(context, AppStrings.ridePostedSuccess);

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const MyRidesScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final authUser = SupabaseService.currentAuthUser;
    if (authUser != null &&
        SupabaseService.currentUserRole == 'passenger' &&
        !_hasSavedLicense) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Offer a Ride'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.horizontalPadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppTheme.maxFormWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Add your driver’s license', style: textTheme.headlineMedium),
                    const SizedBox(height: AppTheme.space8),
                    Text(
                      'A license is required before you can post a ride.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppTheme.space16),
                    ImageUploadCard(
                      title: 'Driver’s license',
                      subtitle: 'Take a photo or choose one from your gallery',
                      imagePath: _licensePhotoPath,
                      onImageSelected: (path) => setState(() => _licensePhotoPath = path),
                    ),
                    const SizedBox(height: AppTheme.space16),
                    PrimaryButton(
                      text: 'Save license and continue',
                      isLoading: _isSavingLicense,
                      onPressed: _licensePhotoPath == null ? null : _saveLicense,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Offer a Ride',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const MyRidesScreen(),
                ),
              );
            },
            child: const Text('My Rides'),
          ),
        ],
      ),
      body: DismissKeyboard(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.horizontalPadding,
                      vertical: AppTheme.space12,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppTheme.maxFormWidth,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Route preview card
                            MapPlaceholder(
                              from: _fromController.text,
                              to: _toController.text,
                            ),
                            const SizedBox(height: AppTheme.space24),

                            // Start location
                            CustomTextField(
                              controller: _fromController,
                              focusNode: _fromFocus,
                              nextFocusNode: _toFocus,
                              label: AppStrings.startLocation,
                              hint: 'e.g. Islamabad (G-10)',
                              prefixIcon: Icons.radio_button_checked_rounded,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => setState(() {}),
                              validator: (value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return 'Please enter a start location';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppTheme.space16),

                            // Destination
                            CustomTextField(
                              controller: _toController,
                              focusNode: _toFocus,
                              nextFocusNode: _priceFocus,
                              label: AppStrings.destination,
                              hint: 'e.g. Lahore (Kalma Chowk)',
                              prefixIcon: Icons.location_on_rounded,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => setState(() {}),
                              validator: (value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return 'Please enter a destination';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppTheme.space16),

                    // Date & Time pickers
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _PickerField(
                            label: 'Date',
                            value: _selectedDate == null
                                ? 'Select date'
                                : Formatters.formatDate(_selectedDate!),
                            icon: Icons.calendar_today_outlined,
                            isPlaceholder: _selectedDate == null,
                            errorText: _showDateError ? 'Required' : null,
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PickerField(
                            label: 'Time',
                            value: _selectedTime == null
                                ? 'Select time'
                                : _selectedTime!.format(context),
                            icon: Icons.schedule_rounded,
                            isPlaceholder: _selectedTime == null,
                            errorText: _showTimeError ? 'Required' : null,
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Seats stepper (1-6)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softSurface,
                        borderRadius: BorderRadius.circular(
                          AppTheme.borderRadius,
                        ),
                        border: Border.all(color: AppColors.accent, width: 1.2),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.event_seat_outlined,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Seats available',
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Decrease seats',
                            onPressed: _seats > 1
                                ? () => setState(() => _seats -= 1)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: AppColors.primary,
                            disabledColor: AppColors.textHint,
                          ),
                          SizedBox(
                            width: 28,
                            child: Text(
                              '$_seats',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Increase seats',
                            onPressed: _seats < 6
                                ? () => setState(() => _seats += 1)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: AppColors.primary,
                            disabledColor: AppColors.textHint,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Price per seat (PKR)
                    CustomTextField(
                      controller: _priceController,
                      focusNode: _priceFocus,
                      nextFocusNode: _notesFocus,
                      label: AppStrings.pricePerSeat,
                      hint: 'e.g. 500',
                      prefixIcon: Icons.payments_outlined,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (value) {
                        final trimmed = (value ?? '').trim();
                        if (trimmed.isEmpty) {
                          return 'Please enter price per seat';
                        }
                        final parsed = int.tryParse(trimmed);
                        if (parsed == null || parsed <= 0) {
                          return 'Enter a valid amount in PKR';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTheme.space16),

                    // Notes (optional)
                    CustomTextField(
                      controller: _notesController,
                      focusNode: _notesFocus,
                      label: AppStrings.notesOptional,
                      hint: 'Pickup point, AC, luggage preference...',
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                    ),
                    if (context.watch<ProfileRepository>().isFemale) ...[
                      const SizedBox(height: AppTheme.space16),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.softSurface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          border: Border.all(color: AppColors.accent),
                        ),
                        child: SwitchListTile(
                          title: const Text(AppStrings.womenOnlyRide),
                          subtitle: const Text(AppStrings.womenOnlyRideSub),
                          value: _womenOnly,
                          activeThumbColor: AppColors.primary,
                          onChanged: (value) =>
                              setState(() => _womenOnly = value),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppTheme.space16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
              // Pinned Post Ride button reachable without scrolling
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.horizontalPadding,
                  AppTheme.space12,
                  AppTheme.horizontalPadding,
                  AppTheme.space16,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  border: Border(
                    top: BorderSide(color: AppColors.accent, width: 0.8),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxFormWidth,
                  ),
                  child: PrimaryButton(
                    text: AppStrings.postRide,
                    isLoading: _isSubmitting,
                    onPressed: _handlePostRide,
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

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.isPlaceholder,
    required this.onTap,
    this.errorText,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool isPlaceholder;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          onTap: onTap,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: Icon(icon, size: 20),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                borderSide: BorderSide(
                  color: hasError ? AppColors.error : AppColors.accent,
                  width: 1.2,
                ),
              ),
            ),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color:
                    isPlaceholder ? AppColors.textHint : AppColors.textPrimary,
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              errorText!,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
