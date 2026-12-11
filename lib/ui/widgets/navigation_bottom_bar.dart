import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NavigationBottomBar extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback onHome;
  final VoidCallback? onNext;
  final String? centerLabel;

  const NavigationBottomBar({
    super.key,
    this.onBack,
    required this.onHome,
    this.onNext,
    this.centerLabel = 'Home',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.06),
            offset: const Offset(0, -4),
            blurRadius: 16,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _navigationButton(
                  label: 'Quay lại',
                  icon: Icons.arrow_back_rounded,
                  onPressed: onBack,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _navigationButton(
                  label: centerLabel ?? 'Home',
                  icon: Icons.home_rounded,
                  onPressed: onHome,
                  primary: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _navigationButton(
                  label: 'Tiếp',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: onNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navigationButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    bool primary = false,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: primary ? Colors.white : AppColors.primaryDark,
        disabledForegroundColor: AppColors.textMuted.withValues(alpha: 0.65),
        backgroundColor: primary ? AppColors.primary : Colors.white,
        disabledBackgroundColor: AppColors.primaryLight.withValues(alpha: 0.35),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: primary || onPressed == null
                ? Colors.transparent
                : AppColors.border,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
