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
        leading: BackButton(onPressed: () => Navigator.pop(context)),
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
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: AppTheme.space8),
                  Text(
                    'Choose the option that fits you. You can offer rides as a driver.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppTheme.space24),
                  _RoleCard(
                    icon: Icons.person_search_rounded,
                    title: 'I want to ride (Passenger)',
                    description: 'Find rides and travel with other people.',
                    selected: _selectedRole == 'passenger',
                    onTap: () => _selectRole('passenger'),
                  ),
                  const SizedBox(height: AppTheme.space16),
                  _RoleCard(
                    icon: Icons.drive_eta_rounded,
                    title: 'I want to offer rides (Driver)',
                    description: 'Share your route and offer seats in your car.',
                    selected: _selectedRole == 'driver',
                    onTap: () => _selectRole('driver'),
                  ),
                  const SizedBox(height: AppTheme.space16),
                  _RoleCard(
                    icon: Icons.people_alt_outlined,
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
    return Card(
      clipBehavior: Clip.antiAlias,
      color: selected ? AppColors.softSurface : AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.accent,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.space16),
          child: Row(
            children: [
              Icon(icon, size: 36, color: AppColors.primary),
              const SizedBox(width: AppTheme.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppTheme.space8),
                    Text(description,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
