import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_constants.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';

// New workers complete their profile here after first login
// They enter: name, Aadhaar number, skill, pincode, daily rate
class WorkerProfileSetup extends ConsumerStatefulWidget {
  const WorkerProfileSetup({super.key});

  @override
  ConsumerState<WorkerProfileSetup> createState() => _WorkerProfileSetupState();
}

class _WorkerProfileSetupState extends ConsumerState<WorkerProfileSetup> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _rateController = TextEditingController();
  final _bioController = TextEditingController();

  String? _selectedSkill;
  bool _isLoading = false;

  // Available skills (must match SkillType enum in backend)
  static const skills = [
    'PLUMBER', 'ELECTRICIAN', 'CARPENTER', 'PAINTER',
    'MASON', 'WELDER', 'AC_TECHNICIAN', 'GENERAL_LABOR',
  ];

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await ApiService().updateWorkerProfile({
        'name': _nameController.text.trim(),
        'aadhaarNumber': _aadhaarController.text.trim(),
        'skill': _selectedSkill,
        'pincode': _pincodeController.text.trim(),
        'city': _cityController.text.trim(),
        'dailyRate': double.parse(_rateController.text),
        'bio': _bioController.text.trim(),
      });

      if (mounted) context.go('/worker-dashboard');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Up Your Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Tell us about yourself', style: AppTextStyles.headline3),
            Text('This helps employers find and trust you',
              style: AppTextStyles.bodySecondary),
            const SizedBox(height: 24),

            _label('Full Name'),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'As on Aadhaar card'),
              validator: (v) => v!.isEmpty ? 'Enter your name' : null,
            ),
            const SizedBox(height: 16),

            _label('Aadhaar Number'),
            TextFormField(
              controller: _aadhaarController,
              keyboardType: TextInputType.number,
              maxLength: 12,
              decoration: const InputDecoration(
                hintText: '12-digit Aadhaar number',
                counterText: '',
              ),
              validator: (v) => v!.length != 12 ? 'Enter valid 12-digit Aadhaar' : null,
            ),
            const SizedBox(height: 16),

            _label('Your Primary Skill'),
            DropdownButtonFormField<String>(
              value: _selectedSkill,
              dropdownColor: AppColors.surface,
              decoration: const InputDecoration(hintText: 'Select your skill'),
              items: skills.map((skill) => DropdownMenuItem(
                value: skill,
                child: Text(skill.replaceAll('_', ' ').toLowerCase().split(' ')
                  .map((w) => w[0].toUpperCase() + w.substring(1)).join(' ')),
              )).toList(),
              onChanged: (v) => setState(() => _selectedSkill = v),
              validator: (v) => v == null ? 'Select your skill' : null,
            ),
            const SizedBox(height: 16),

            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _label('Pincode'),
                TextFormField(
                  controller: _pincodeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    hintText: '201001', counterText: ''),
                  validator: (v) => v!.length != 6 ? 'Valid pincode required' : null,
                ),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _label('City'),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(hintText: 'Ghaziabad'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
              ])),
            ]),
            const SizedBox(height: 16),

            _label('Daily Rate (₹)'),
            TextFormField(
              controller: _rateController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'e.g., 850 for ₹850/day',
                prefixText: '₹ '),
              validator: (v) => v!.isEmpty ? 'Enter your daily rate' : null,
            ),
            const SizedBox(height: 16),

            _label('About You (Optional)'),
            TextFormField(
              controller: _bioController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g., 5 years experience in plumbing, specialise in pipeline repair...',
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isLoading ? null : _saveProfile,
              child: _isLoading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Text('Save & Continue →'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
  );
}
