import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_constants.dart';
import '../../providers/auth_provider.dart';

class PhoneEntryScreen extends ConsumerStatefulWidget {
  const PhoneEntryScreen({super.key});
  @override
  ConsumerState<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends ConsumerState<PhoneEntryScreen> {
  final _phoneController = TextEditingController();
  String? _selectedRole;

  @override
  void dispose() { _phoneController.dispose(); super.dispose(); }

  void _proceedToOtp() {
    final phone = _phoneController.text.trim();
    if (phone.length != 10 || !RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid 10-digit mobile number')));
      return;
    }
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select your role')));
      return;
    }
    context.push('/otp', extra: {'phone': phone, 'role': _selectedRole!});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height
                - MediaQuery.of(context).padding.top
                - MediaQuery.of(context).padding.bottom - 48,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const Text('ShramikLink',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 8),
                  Text('Find verified workers in minutes', style: AppTextStyles.bodySecondary),
                  const SizedBox(height: 48),
                  Text('I am a...', style: AppTextStyles.headline3),
                  const SizedBox(height: 16),
                  Row(children: [
                    _RoleCard(title: 'Worker', subtitle: 'Find jobs & earn', icon: 'ðŸ”§',
                      isSelected: _selectedRole == 'WORKER',
                      onTap: () => setState(() => _selectedRole = 'WORKER')),
                    const SizedBox(width: 12),
                    _RoleCard(title: 'Employer', subtitle: 'Hire workers', icon: 'ðŸ ',
                      isSelected: _selectedRole == 'EMPLOYER',
                      onTap: () => setState(() => _selectedRole = 'EMPLOYER')),
                  ]),
                  const SizedBox(height: 32),
                  const Text('Mobile Number',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      hintText: '10-digit mobile number',
                      prefixText: '+91  ',
                      counterText: '',
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _proceedToOtp,
                    child: const Text('Get OTP â†’'),
                  ),
                  const SizedBox(height: 12),
                  Center(child: Text(
                    'By continuing, you agree to our Terms & Privacy Policy',
                    style: AppTextStyles.caption,
                    textAlign: TextAlign.center,
                  )),
                  const SizedBox(height: 8),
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
  final String title, subtitle, icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({required this.title, required this.subtitle,
    required this.icon, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.transparent, width: 2),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(
              fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            Text(subtitle, style: AppTextStyles.caption),
          ]),
        ),
      ),
    );
  }
}
