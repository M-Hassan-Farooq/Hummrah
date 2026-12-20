import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../data/profile_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/primary_button.dart';
import 'my_bookings_screen.dart';
import 'search_results_screen.dart';

/// Passenger tab to search for available carpool rides.
class FindRideScreen extends StatefulWidget {
  const FindRideScreen({super.key});

  @override
  State<FindRideScreen> createState() => _FindRideScreenState();
}

class _FindRideScreenState extends State<FindRideScreen> {
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  DateTime? _selectedDate;
  bool _womenOnly = false;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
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
      });
    }
  }

  void _handleSearch() {
    FocusScope.of(context).unfocus();
    final profileRepo = context.read<ProfileRepository>();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SearchResultsScreen(
          from: _fromController.text.trim(),
          to: _toController.text.trim(),
          date: _selectedDate,
          womenOnly: _womenOnly || profileRepo.womenOnlyFilter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profileRepo = context.watch<ProfileRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Find a Ride',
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
                  builder: (_) => const MyBookingsScreen(),
                ),
              );
            },
            child: const Text('My Bookings'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.horizontalPadding,
              vertical: 16,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxFormWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Where are you going?',
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Leave fields empty to browse all available rides.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textHint,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 24),

                  CustomTextField(
                    controller: _fromController,
                    label: 'From',
                    hint: 'e.g. Islamabad, Rawalpindi, Lahore',
                    prefixIcon: Icons.radio_button_checked_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _toController,
                    label: 'To',
                    hint: 'e.g. Lahore, Air University, Multan',
                    prefixIcon: Icons.location_on_rounded,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 16),

                  // Optional date picker
                  InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date (Optional)',
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        suffixIcon: _selectedDate != null
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  setState(() => _selectedDate = null);
                                },
                                tooltip: 'Clear date',
                              )
                            : null,
                      ),
                      child: Text(
                        _selectedDate == null
                            ? 'Any date'
                            : Formatters.formatDate(_selectedDate!),
                        style: TextStyle(
                          fontSize: 14,
                          color: _selectedDate == null
                              ? AppColors.textHint
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (profileRepo.isFemale) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.softSurface,
                        borderRadius:
                            BorderRadius.circular(AppTheme.borderRadius),
                        border: Border.all(color: AppColors.accent),
                      ),
                      child: SwitchListTile(
                        title: const Text('Women-only rides'),
                        value: _womenOnly || profileRepo.womenOnlyFilter,
                        activeThumbColor: AppColors.primary,
                        onChanged: (value) {
                          setState(() => _womenOnly = value);
                          profileRepo.setWomenOnlyFilter(value);
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  PrimaryButton(
                    text: 'Search Rides',
                    onPressed: _handleSearch,
                  ),
                  const SizedBox(height: 28),

                  // Quick popular routes chips
                  Text(
                    'Popular routes',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PopularRouteChip(
                        label: 'Islamabad → Lahore',
                        onTap: () {
                          _fromController.text = 'Islamabad';
                          _toController.text = 'Lahore';
                          _handleSearch();
                        },
                      ),
                      _PopularRouteChip(
                        label: 'Rawalpindi → Air University',
                        onTap: () {
                          _fromController.text = 'Rawalpindi';
                          _toController.text = 'Air University';
                          _handleSearch();
                        },
                      ),
                      _PopularRouteChip(
                        label: 'Lahore → Multan',
                        onTap: () {
                          _fromController.text = 'Lahore';
                          _toController.text = 'Multan';
                          _handleSearch();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PopularRouteChip extends StatelessWidget {
  const _PopularRouteChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      backgroundColor: AppColors.softSurface,
      side: const BorderSide(color: AppColors.accent),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(99),
      ),
      onPressed: onTap,
    );
  }
}
