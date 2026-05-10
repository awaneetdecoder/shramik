import 'package:flutter/material.dart';
import '../../utils/app_constants.dart';

// This screen is no longer needed (role is selected on the login screen)
// Kept as a placeholder for future use (e.g., switching roles)
class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Role Selection', style: AppTextStyles.headline2),
      ),
    );
  }
}
