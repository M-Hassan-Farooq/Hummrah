import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../data/connectivity_service.dart';
import '../../utils/formatters.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../data/ride_route_service.dart';
import '../../l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/map_placeholder.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ride_route_map.dart';
import '../../data/supabase_service.dart';
import '../../models/driver_license_submission.dart';
import '../../models/ride_route.dart';
import '../../models/user.dart';
import '../profile/vehicle_details_screen.dart';
import '../profile/driver_license_screen.dart';
import 'pick_ride_location_screen.dart';
import 'my_rides_screen.dart';

/// Driver form for posting a new carpool ride.
class OfferRideScreen extends StatefulWidget {
  const OfferRideScreen({super.key, this.isCheckingAccess = false});

  final bool isCheckingAccess;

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
  bool _fromNeedsManualLabel = false;
  bool _toNeedsManualLabel = false;
  bool _isSubmitting = false;
  bool _isSavingLicense = false;
  bool _isLoadingRoute = false;
  RideRoute? _route;
  LatLng? _fromPoint;
  LatLng? _toPoint;

  Future<void> _pickLocation({required bool isOrigin}) async {
    final point = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute<LatLng>(
        builder: (_) => PickRideLocationScreen(
          title: isOrigin ? 'Choose starting point' : 'Choose destination',
        ),
      ),
    );
    if (point == null || !mounted) return;
    try {
      final label = await RideRouteService.labelForPoint(point);
      if (!mounted) return;
      _applyPickedLocation(point, label, isOrigin: isOrigin);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (isOrigin) {
          _fromPoint = point;
          _fromController.clear();
          _fromNeedsManualLabel = true;
        } else {
          _toPoint = point;
          _toController.clear();
          _toNeedsManualLabel = true;
        }
        _route = null;
      });
      (isOrigin ? _fromFocus : _toFocus).requestFocus();
      AppSnackbar.showError(
        context,
        'Name this map pin: enter a nearby place or area in the focused field.',
      );
    }
  }

  void _applyPickedLocation(
    LatLng point,
    String label, {
    required bool isOrigin,
  }) {
    setState(() {
      if (isOrigin) {
        _fromPoint = point;
        _fromController.text = label;
        _fromNeedsManualLabel = false;
      } else {
        _toPoint = point;
        _toController.text = label;
        _toNeedsManualLabel = false;
      }
      _route = null;
    });
  }

  Future<void> _previewRoute() async {
    final from = _fromController.text.trim();
    final to = _toController.text.trim();
    if (from.isEmpty || to.isEmpty) {
      AppSnackbar.showError(context, 'Enter both locations to preview the route.');
      return;
    }
    setState(() => _isLoadingRoute = true);
    try {
      final route = await RideRouteService.calculate(
        from,
        to,
        fromPoint: _fromPoint,
        toPoint: _toPoint,
      );
      if (mounted) {
        setState(() {
          _route = route;
          if (_fromPoint != null && route.fromLabel != null) {
            _fromController.text = route.fromLabel!;
          }
          if (_toPoint != null && route.toLabel != null) {
            _toController.text = route.toLabel!;
          }
        });
      }
    } catch (error) {
      if (mounted) AppSnackbar.showError(context, 'Could not load route: $error');
    } finally {
      if (mounted) setState(() => _isLoadingRoute = false);
    }
  }

  String _extension(String path) {
    final dot = path.lastIndexOf('.');
    return dot < 0 ? 'jpg' : path.substring(dot + 1).toLowerCase();
  }

  Future<void> _saveLicense(DriverLicenseSubmission submission) async {
    final user = SupabaseService.currentAuthUser;
    if (user == null) return;

    setState(() => _isSavingLicense = true);
    try {
      final frontStoragePath = await SupabaseService.uploadPrivateFile(
        bucket: 'licenses',
        storagePath: '${user.id}/license_front.${_extension(submission.frontPhotoPath)}',
        localPath: submission.frontPhotoPath,
      );
      final backPath = submission.backPhotoPath;
      final backStoragePath = backPath == null
          ? null
          : await SupabaseService.uploadPrivateFile(
              bucket: 'licenses',
              storagePath: '${user.id}/license_back.${_extension(backPath)}',
              localPath: backPath,
            );
      await context.read<ProfileRepository>().saveDriverLicense(
            submission,
            frontStoragePath: frontStoragePath,
            backStoragePath: backStoragePath,
          );
      if (!mounted) return;
      setState(() {});
      AppSnackbar.showSuccess(context, 'License submitted. Ride offers unlock after verification.');
      Navigator.of(context).pop();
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
          routePolyline: _route?.encodedPolyline ?? '',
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
      _route = null;
      _fromPoint = null;
      _toPoint = null;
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
    final profile = context.watch<ProfileRepository>().currentUser;
    if (widget.isCheckingAccess) {
      return Scaffold(
        appBar: AppBar(title: Text('Offer a Ride'), automaticallyImplyLeading: false),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final canOfferRides =
        (profile.role == UserRole.driver || profile.role == UserRole.both) &&
        profile.driverStatus == DriverStatus.verified;
    if (!canOfferRides) {
      final isPending = profile.driverStatus == DriverStatus.pending;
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
                    Text(
                      authUser == null
                          ? 'Sign in to offer rides'
                          : isPending
                              ? 'Driver verification pending'
                              : 'Apply to offer rides',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppTheme.space8),
                    Text(
                      authUser == null
                          ? 'Sign in or create an account before offering rides.'
                          : isPending
                          ? 'Your license is under review. You can post rides after your driver status is approved.'
                          : profile.driverStatus == DriverStatus.rejected &&
                                  (profile.rejectionReason?.isNotEmpty ?? false)
                              ? 'Your license review needs changes: ${profile.rejectionReason} Submit updated details for another review.'
                              : 'Submit your license details for review. Ride posting becomes available after approval.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppTheme.space16),
                    if (authUser == null)
                      PrimaryButton(
                        text: 'Go to login',
                        onPressed: () => Navigator.pushNamed(context, '/login'),
                      )
                    else if (!isPending)
                      PrimaryButton(
                        text: context.read<ProfileRepository>().myVehicle == null
                            ? 'Add vehicle details'
                            : 'Enter license details',
                        isLoading: _isSavingLicense,
                        onPressed: _isSavingLicense
                            ? null
                            : () {
                                final profileRepo =
                                    context.read<ProfileRepository>();
                                final vehicle = profileRepo.myVehicle;
                                if (vehicle == null) {
                                  Navigator.of(context).push(MaterialPageRoute<void>(
                                    builder: (_) => VehicleDetailsScreen(
                                      initialVehicle: vehicle,
                                      onSave: (savedVehicle) async {
                                        await profileRepo.saveVehicle(savedVehicle);
                                        if (!mounted) return;
                                        Navigator.of(context).pushReplacement(
                                          MaterialPageRoute<void>(
                                            builder: (_) => DriverLicenseScreen(
                                              accountName: profileRepo.currentUser.name,
                                              onSubmit: _saveLicense,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ));
                                } else {
                                  Navigator.of(context).push(MaterialPageRoute<void>(
                                    builder: (_) => DriverLicenseScreen(
                                      accountName: profile.name,
                                      initialSubmission: null,
                                      onSubmit: _saveLicense,
                                    ),
                                  ));
                                }
                              },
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
                            _route == null
                                ? MapPlaceholder(
                                    from: _fromController.text,
                                    to: _toController.text,
                                  )
                                : RideRouteMap(route: _route!),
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
                              onChanged: (_) => setState(() {
                                _route = null;
                                _fromPoint = null;
                                _fromNeedsManualLabel = false;
                              }),
                              validator: (value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return 'Please enter a start location';
                                }
                                return null;
                              },
                            ),
                            if (_fromNeedsManualLabel)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(start: 12, top: 4),
                                child: Text(
                                  'Enter a nearby place or area name for this map pin.',
                                  style: TextStyle(color: AppColors.error, fontSize: 12),
                                ),
                              ),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: () => _pickLocation(isOrigin: true),
                                icon: const Icon(Icons.map_outlined),
                                label: const Text('Choose starting point on map'),
                              ),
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
                              onChanged: (_) => setState(() {
                                _route = null;
                                _toPoint = null;
                                _toNeedsManualLabel = false;
                              }),
                              validator: (value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return 'Please enter a destination';
                                }
                                return null;
                              },
                            ),
                            if (_toNeedsManualLabel)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(start: 12, top: 4),
                                child: Text(
                                  'Enter a nearby place or area name for this map pin.',
                                  style: TextStyle(color: AppColors.error, fontSize: 12),
                                ),
                              ),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: () => _pickLocation(isOrigin: false),
                                icon: const Icon(Icons.map_outlined),
                                label: const Text('Choose destination on map'),
                              ),
                            ),
                            const SizedBox(height: AppTheme.space16),
                            OutlinedButton.icon(
                              onPressed: _isLoadingRoute ? null : _previewRoute,
                              icon: _isLoadingRoute
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.route_rounded),
                              label: Text(_route == null ? 'Preview route on map' : 'Update route preview'),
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
