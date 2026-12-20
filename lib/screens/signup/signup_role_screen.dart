import 'package:flutter/material.dart';
import '../../models/signup_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_progress_bar.dart';

class SignupRoleScreen extends StatefulWidget {
  const SignupRoleScreen({super.key, required this.signupData});

  final SignupData signupData;

  @override
  State<SignupRoleScreen> createState() => _SignupRoleScreenState();
}

class _SignupRoleScreenState extends State<SignupRoleScreen> {
  late String _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.signupData.role;
  }

  void _selectRole(String role) {
    setState(() => _selectedRole = role);
    widget.signupData.role = role;
  }

  void _continue() {
    Navigator.pushNamed(
      context,
      '/signup/gender',
      arguments: widget.signupData,
    );
  }

  @override
  Widget build(BuildContext context) {
    final includesDriverVerification = _selectedRole != 'passenger';
    final totalSteps = includesDriverVerification ? 7 : 5;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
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
                  StepProgressBar(currentStep: 2, totalSteps: totalSteps),
                  const SizedBox(height: AppTheme.space24),
                  Text('How do you want to use Hummrah?',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: AppTheme.space8),
                  Text(
                    'Choose the option that fits you. You can offer rides as a driver.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.textHint),
                  ),
                  const SizedBox(height: AppTheme.space24),
                  _RoleCard(
                    icon: Icons.person_search_rounded,
                    title: 'I want to ride (Passenger)',
                    description: 'Find rides and travel with other people.',
                    selected: _selectedRole == 'passenger',
                    onTap: () => _selectRole('passenger'),
                  ),
                  const SizedBox(height: AppTheme.space12),
                  _RoleCard(
                    icon: Icons.drive_eta_rounded,
                    title: 'I want to offer rides (Driver)',
                    description: 'Share your route and offer seats in your car.',
                    selected: _selectedRole == 'driver',
                    onTap: () => _selectRole('driver'),
                  ),
                  const SizedBox(height: AppTheme.space12),
                  _RoleCard(
                    icon: Icons.people_alt_rounded,
                    title: 'I want to ride and offer rides (Both)',
                    description: 'Find rides and offer rides after driver verification.',
                    selected: _selectedRole == 'both',
                    onTap: () => _selectRole('both'),
                  ),
                  const SizedBox(height: AppTheme.space24),
                  PrimaryButton(text: 'Continue', onPressed: _continue),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? AppColors.softSurface : AppColors.sand.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.accent,
            width: selected ? 2 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.space16),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.sand,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 26,
                      color: selected ? AppColors.gold : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppTheme.space16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.accent,
                        width: 1.5,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: AppColors.onPrimary,
                          )
                        : null,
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
