import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../data/profile_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/vehicle.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/dismiss_keyboard.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/permission_helper.dart';
import '../../widgets/primary_button.dart';

/// Allows a driver to add, edit, or remove their vehicle details.
class VehicleDetailsScreen extends StatefulWidget {
  const VehicleDetailsScreen({super.key});

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _makeModelCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _seatsCtrl = TextEditingController(text: '4');

  String? _photoPath;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final existing = context.read<ProfileRepository>().myVehicle;
    if (existing != null) {
      _loadVehicle(existing);
    }
  }

  void _loadVehicle(Vehicle v) {
    _makeModelCtrl.text = v.makeModel;
    _colorCtrl.text = v.color;
    _plateCtrl.text = v.plateNumber;
    _seatsCtrl.text = v.seats.toString();
    _photoPath = v.photoPath;
  }

  @override
  void dispose() {
    _makeModelCtrl.dispose();
    _colorCtrl.dispose();
    _plateCtrl.dispose();
    _seatsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() => _photoPath = picked.path);
      }
    } on PlatformException catch (e) {
      if (mounted) {
        await PermissionHelper.handlePickerException(
          context,
          e,
          ImageSource.gallery,
        );
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(context, 'Could not pick car photo.');
      }
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final vehicle = Vehicle(
      makeModel: _makeModelCtrl.text.trim(),
      color: _colorCtrl.text.trim(),
      plateNumber: _plateCtrl.text.trim().toUpperCase(),
      seats: int.parse(_seatsCtrl.text.trim()),
      photoPath: _photoPath,
    );
    context.read<ProfileRepository>().saveVehicle(vehicle);
    setState(() => _isEditing = false);

    AppSnackbar.showSuccess(context, 'Vehicle details saved!');
  }

  @override
  Widget build(BuildContext context) {
    final profileRepo = context.watch<ProfileRepository>();
    final vehicle = profileRepo.myVehicle;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vehicle Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          if (vehicle != null && !_isEditing)
            TextButton(
              onPressed: () {
                _loadVehicle(vehicle);
                setState(() => _isEditing = true);
              },
              child: const Text('Edit'),
            ),
        ],
      ),
      body: SafeArea(
        child: vehicle == null && !_isEditing
            ? EmptyState(
                icon: Icons.directions_car_outlined,
                title: 'No vehicle added yet',
                subtitle:
                    'Add your car make, color, and plate number so passengers can recognize your ride.',
                actionLabel: 'Add Vehicle',
                onAction: () => setState(() => _isEditing = true),
              )
            : _isEditing
                ? DismissKeyboard(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.horizontalPadding,
                        vertical: AppTheme.space16,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              button: true,
                              label: 'Add or change car photo',
                              child: GestureDetector(
                                onTap: _pickPhoto,
                                child: Container(
                                  height: 150,
                                  decoration: BoxDecoration(
                                    color: AppColors.softSurface,
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.borderRadius,
                                    ),
                                    border: Border.all(color: AppColors.accent),
                                    image: _photoPath != null &&
                                            File(_photoPath!).existsSync()
                                        ? DecorationImage(
                                            image: FileImage(File(_photoPath!)),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: _photoPath != null &&
                                          File(_photoPath!).existsSync()
                                      ? null
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.add_a_photo_outlined,
                                              size: 32,
                                              color: AppColors.primary,
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Add optional car photo',
                                              style: TextStyle(
                                                color: AppTheme
                                                    .textMutedAccessible,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.space16),
                            CustomTextField(
                              controller: _makeModelCtrl,
                              label: 'Make & Model',
                              hint: 'e.g. Honda Civic 2022',
                              prefixIcon: Icons.directions_car_outlined,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: AppTheme.space16),
                            CustomTextField(
                              controller: _colorCtrl,
                              label: 'Color',
                              hint: 'e.g. Pearl White',
                              prefixIcon: Icons.palette_outlined,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: AppTheme.space16),
                            CustomTextField(
                              controller: _plateCtrl,
                              label: 'Plate Number',
                              hint: 'e.g. ICT-22-4812',
                              prefixIcon: Icons.confirmation_number_outlined,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.next,
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: AppTheme.space16),
                            CustomTextField(
                              controller: _seatsCtrl,
                              label: 'Passenger Seats',
                              hint: 'e.g. 4',
                              prefixIcon: Icons.event_seat_outlined,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (v) {
                                final n = int.tryParse((v ?? '').trim());
                                if (n == null || n < 1 || n > 8) {
                                  return 'Enter seats between 1 and 8';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _save(),
                            ),
                            const SizedBox(height: AppTheme.space24),
                            PrimaryButton(
                              text: 'Save Vehicle',
                              onPressed: _save,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.horizontalPadding,
                      vertical: 16,
                    ),
                    children: [
                      if (vehicle!.photoPath != null &&
                          File(vehicle.photoPath!).existsSync())
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          child: Image.file(
                            File(vehicle.photoPath!),
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      if (vehicle.photoPath != null &&
                          File(vehicle.photoPath!).existsSync())
                        const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.softSurface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          border: Border.all(color: AppColors.accent),
                        ),
                        child: Column(
                          children: [
                            _RowItem(label: 'Car', value: vehicle.makeModel),
                            const Divider(color: AppColors.accent, height: 22),
                            _RowItem(label: 'Color', value: vehicle.color),
                            const Divider(color: AppColors.accent, height: 22),
                            _RowItem(label: 'Plate', value: vehicle.plateNumber),
                            const Divider(color: AppColors.accent, height: 22),
                            _RowItem(label: 'Seats', value: '${vehicle.seats}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final confirmed = await ConfirmDialog.show(
                            context,
                            title: AppStrings.removeVehicleTitle,
                            message: AppStrings.removeVehicleMessage,
                            confirmLabel: AppStrings.remove,
                          );
                          if (!confirmed || !context.mounted) return;
                          profileRepo.deleteVehicle();
                          AppSnackbar.showSuccess(context, 'Vehicle removed.');
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Remove Vehicle'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.borderRadius),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textHint),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
