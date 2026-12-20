import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../data/profile_repository.dart';
import '../../data/ride_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/map_placeholder.dart';
import '../../widgets/primary_button.dart';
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

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _seats = 3;
  bool _showDateError = false;
  bool _showTimeError = false;
  bool _womenOnly = false;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _priceController.dispose();
    _notesController.dispose();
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

  void _handlePostRide() {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;

    setState(() {
      _showDateError = _selectedDate == null;
      _showTimeError = _selectedTime == null;
    });

    if (!isFormValid || _selectedDate == null || _selectedTime == null) {
      return;
    }

    final dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final price = int.parse(_priceController.text.trim());

    context.read<RideRepository>().postRide(
          from: _fromController.text.trim(),
          to: _toController.text.trim(),
          dateTime: dateTime,
          totalSeats: _seats,
          pricePerSeat: price,
          notes: _notesController.text.trim(),
          womenOnly: _womenOnly,
        );

    // Reset form for the next ride post
    _formKey.currentState?.reset();
    _fromController.clear();
    _toController.clear();
    _priceController.clear();
    _notesController.clear();
    setState(() {
      _selectedDate = null;
      _selectedTime = null;
      _seats = 3;
      _showDateError = false;
      _showTimeError = false;
      _womenOnly = false;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Ride posted successfully!'),
        ),
      );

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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.horizontalPadding,
              vertical: 12,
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
                    const SizedBox(height: 20),

                    // Start location
                    CustomTextField(
                      controller: _fromController,
                      label: 'Start Location',
                      hint: 'e.g. Islamabad (G-10)',
                      prefixIcon: Icons.radio_button_checked_rounded,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'Please enter a start location';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Destination
                    CustomTextField(
                      controller: _toController,
                      label: 'Destination',
                      hint: 'e.g. Lahore (Kalma Chowk)',
                      prefixIcon: Icons.location_on_rounded,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'Please enter a destination';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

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
                            onPressed: _seats > 1
                                ? () => setState(() => _seats -= 1)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: AppColors.primary,
                            disabledColor: AppColors.textHint,
                          ),
                          SizedBox(
                            width: 24,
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
                      label: 'Price per Seat (PKR)',
                      hint: 'e.g. 500',
                      prefixIcon: Icons.payments_outlined,
                      keyboardType: TextInputType.number,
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
                    const SizedBox(height: 16),

                    // Notes (optional)
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        hintText: 'Pickup point, AC, luggage preference...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (context.watch<ProfileRepository>().isFemale) ...[
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.softSurface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadius),
                          border: Border.all(color: AppColors.accent),
                        ),
                        child: SwitchListTile(
                          title: const Text('Women-only ride'),
                          subtitle: const Text(
                            'Only female passengers can see and join this ride.',
                          ),
                          value: _womenOnly,
                          activeThumbColor: AppColors.primary,
                          onChanged: (value) =>
                              setState(() => _womenOnly = value),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    PrimaryButton(
                      text: 'Post Ride',
                      onPressed: _handlePostRide,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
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
