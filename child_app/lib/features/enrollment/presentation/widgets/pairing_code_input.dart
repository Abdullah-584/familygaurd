import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class PairingCodeInput extends StatelessWidget {
  final TextEditingController controller;
  final String? error;

  const PairingCodeInput({super.key, required this.controller, this.error});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.characters,
      maxLength: 8,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        hintText: '------',
        counterText: '',
        errorText: error,
        filled: true,
        fillColor: AppColors.backgroundLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
      ),
    );
  }
}
