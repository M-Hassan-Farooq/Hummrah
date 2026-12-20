import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/vehicle.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/image_upload_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

/// Reusable vehicle form for signup, profile editing, and driver upgrades.
class VehicleDetailsScreen extends StatefulWidget {
  const VehicleDetailsScreen({
    super.key,
    this.initialVehicle,
    this.onSave,
    this.progressStep,
  });

  final Vehicle? initialVehicle;
  final ValueChanged<Vehicle>? onSave;
  final int? progressStep;

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _makeModelController;
  late final TextEditingController _colorController;
  late final TextEditingController _plateController;
  late int _seats;
  String? _photoPath;
  bool _isSaving = false;
  bool _hasExistingVehicle = false;

  static final _platePattern = RegExp(
    r'^[A-Z]{2,4}(?:[- ]?\d{3,4}|[- ]\d{1,2}[- ]\d{3,4})$',
  );

  @override
  void initState() {
    super.initState();
    final vehicle = widget.initialVehicle ??
        (widget.onSave == null
            ? context.read<ProfileRepository>().myVehicle
            : null);
    _makeModelController = TextEditingController(text: vehicle?.makeModel);
    _colorController = TextEditingController(text: vehicle?.color);
    _plateController = TextEditingController(text: vehicle?.plateNumber);
    _seats = vehicle?.seats ?? 4;
    _photoPath = vehicle?.photoPath;
    _hasExistingVehicle = vehicle != null;
  }

  @override
  void dispose() {
    _makeModelController.dispose();
    _colorController.dispose();
    _plateController.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if ((value ?? '').trim().isEmpty) return 'Enter the $label';
    return null;
  }

  String? _validatePlate(String? value) {
    final plate = (value ?? '').trim().toUpperCase();
    if (plate.isEmpty) return 'Enter the plate number';
    if (!_platePattern.hasMatch(plate)) {
      return 'Use a plate such as ABC-123 or ABC-1234';
    }
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final vehicle = Vehicle(
      makeModel: _makeModelController.text.trim(),
      color: _colorController.text.trim(),
      plateNumber: _plateController.text.trim().toUpperCase(),
      seats: _seats,
      photoPath: _photoPath,
    );

    if (widget.onSave != null) {
      widget.onSave!(vehicle);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await context.read<ProfileRepository>().saveVehicle(vehicle);
      if (!mounted) return;
      AppSnackbar.showSuccess(context, 'Vehicle details saved.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, 'Could not save vehicle: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _removeVehicle() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.removeVehicleTitle,
      message: AppStrings.removeVehicleMessage,
      confirmLabel: AppStrings.remove,
    );
    if (!confirmed || !mounted) return;
    context.read<ProfileRepository>().deleteVehicle();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const Text('Vehicle Details'),
      ),
      body: DismissKeyboard(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.horizontalPadding,
                vertical: AppTheme.space16,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppTheme.maxFormWidth),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.progressStep != null) ...[
                        StepProgressBar(
                          currentStep: widget.progressStep!,
                          totalSteps: 7,
                        ),
                        const SizedBox(height: AppTheme.space24),
                      ],
                      Text(
                        'Tell us about your car',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppTheme.space8),
                      Text(
                        'Add details passengers can use to recognize your vehicle.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppTheme.space16),
                      ImageUploadCard(
                        title: 'Car photo (optional)',
                        subtitle: 'Take a photo or choose one from your gallery',
                        imagePath: _photoPath,
                        onImageSelected: (path) => setState(() => _photoPath = path),
                      ),
                      const SizedBox(height: AppTheme.space16),
                      CustomTextField(
                        controller: _makeModelController,
                        label: 'Make and model',
                        hint: 'e.g. Honda Civic 2022',
                        prefixIcon: Icons.directions_car_outlined,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: (value) => _required(value, 'make and model'),
                      ),
                      const SizedBox(height: AppTheme.space16),
                      CustomTextField(
                        controller: _colorController,
                        label: 'Color',
                        hint: 'e.g. Pearl White',
                        prefixIcon: Icons.palette_outlined,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: (value) => _required(value, 'color'),
                      ),
                      const SizedBox(height: AppTheme.space16),
                      CustomTextField(
                        controller: _plateController,
                        label: 'Plate number',
                        hint: 'e.g. ABC-123 or ABC-1234',
                        prefixIcon: Icons.confirmation_number_outlined,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.done,
                        validator: _validatePlate,
                        onFieldSubmitted: (_) => _save(),
                      ),
                      const SizedBox(height: AppTheme.space16),
                      _SeatStepper(
                        value: _seats,
                        onChanged: (value) => setState(() => _seats = value),
                      ),
                      const SizedBox(height: AppTheme.space24),
                      PrimaryButton(
                        text: widget.onSave == null ? 'Save Vehicle' : 'Continue',
                        isLoading: _isSaving,
                        onPressed: _save,
                      ),
                      if (widget.onSave == null && _hasExistingVehicle) ...[
                        const SizedBox(height: AppTheme.space8),
                        TextButton.icon(
                          onPressed: _removeVehicle,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Remove Vehicle'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                        ),
                      ],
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

class _SeatStepper extends StatelessWidget {
  const _SeatStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Passenger seats',
        prefixIcon: Icon(Icons.event_seat_outlined),
      ),
      child: Row(
        children: [
          Expanded(child: Text('$value seats')),
          IconButton(
            tooltip: 'Remove a seat',
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          Text('$value', style: Theme.of(context).textTheme.titleMedium),
          IconButton(
            tooltip: 'Add a seat',
            onPressed: value < 8 ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}
