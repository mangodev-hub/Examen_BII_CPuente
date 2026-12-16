import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum StepStatus { pending, inProgress, done, failed }

/// Paso numerado con estado ("Phone verified ✓" en el diseño).
class StatusStepTile extends StatelessWidget {
  const StatusStepTile({
    super.key,
    required this.number,
    required this.label,
    required this.status,
  });

  final int number;
  final String label;
  final StepStatus status;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.background,
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
          SizedBox.square(dimension: 22, child: _trailing()),
        ],
      ),
    );
  }

  Widget _trailing() {
    return switch (status) {
      StepStatus.done => const CircleAvatar(
        backgroundColor: AppColors.primary,
        child: Icon(Icons.check_rounded, size: 14, color: Colors.white),
      ),
      StepStatus.inProgress => const CircularProgressIndicator(
        strokeWidth: 2,
        color: AppColors.primary,
      ),
      StepStatus.failed => const CircleAvatar(
        backgroundColor: AppColors.danger,
        child: Icon(Icons.close_rounded, size: 14, color: Colors.white),
      ),
      StepStatus.pending => const SizedBox.shrink(),
    };
  }
}
