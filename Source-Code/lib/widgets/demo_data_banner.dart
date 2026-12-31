import 'package:material_ui/material_ui.dart';

/// Reusable banner indicating fictional local demo data and masked privacy.
class DemoDataBanner extends StatelessWidget {
  const DemoDataBanner({
    super.key,
    this.message =
        'Fictional local demo data. Seller contacts & exact addresses stay hidden until a pickup is accepted.',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
