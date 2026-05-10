import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../utils/app_constants.dart';
import '../../providers/auth_provider.dart';

// User enters the 6-digit OTP received via SMS
// In mock mode, the OTP is shown in a banner for easy testing
class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  final String role;

  const OtpScreen({super.key, required this.phone, required this.role});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  String _otp = '';
  String? _mockOtp; // Shown in dev mode banner

  @override
  void initState() {
    super.initState();
    _requestOtp();
  }

  Future<void> _requestOtp() async {
    final notifier = ref.read(authProvider.notifier);
    final mockOtp = await notifier.sendOtp(widget.phone);
    if (mounted && mockOtp != null) {
      setState(() => _mockOtp = mockOtp);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otp.length != 6) return;

    final notifier = ref.read(authProvider.notifier);
    final isNewUser = await notifier.verifyOtp(widget.phone, _otp, widget.role);

    if (!mounted) return;

    // Navigate based on login result
    if (ref.read(authProvider).error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(authProvider).error!)),
      );
      return;
    }

    if (isNewUser && widget.role == 'WORKER') {
      context.go('/worker-profile-setup'); // New worker needs to fill profile
    } else if (widget.role == 'WORKER') {
      context.go('/worker-dashboard');
    } else {
      context.go('/employer-home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enter OTP', style: AppTextStyles.headline2),
            const SizedBox(height: 8),
            Text('Sent to +91 ${widget.phone}',
              style: AppTextStyles.bodySecondary),

            // Dev mode banner: shows OTP so testers don't need real SMS
            if (_mockOtp != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                ),
                child: Row(children: [
                  const Icon(Icons.developer_mode, color: AppColors.warning, size: 16),
                  const SizedBox(width: 8),
                  Text('Dev mode OTP: $_mockOtp',
                    style: AppTextStyles.body.copyWith(color: AppColors.warning)),
                ]),
              ),
            ],

            const SizedBox(height: 40),

            // 6-box OTP input field
            PinCodeTextField(
              appContext: context,
              length: 6,
              keyboardType: TextInputType.number,
              animationType: AnimationType.fade,
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(12),
                fieldHeight: 56,
                fieldWidth: 48,
                activeFillColor: AppColors.surfaceLight,
                inactiveFillColor: AppColors.surface,
                selectedFillColor: AppColors.surfaceLight,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.divider,
                selectedColor: AppColors.primary,
              ),
              enableActiveFill: true,
              onChanged: (value) => _otp = value,
              onCompleted: (_) => _verifyOtp(), // Auto-verify when 6 digits entered
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: auth.isLoading ? null : _verifyOtp,
              child: auth.isLoading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Text('Verify OTP'),
            ),

            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: _requestOtp,
                child: Text("Didn't receive OTP? Resend",
                  style: AppTextStyles.body.copyWith(color: AppColors.primary)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
