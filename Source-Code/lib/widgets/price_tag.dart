import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';

/// Displays prices clearly in Indian Rupees (INR) with accessible semantics.
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.amountInr,
    this.large = false,
  });

  final int amountInr;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = formatInr(amountInr);
    final style = (large ? theme.textTheme.headlineSmall : theme.textTheme.titleMedium)?.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.primary,
    );

    return Semantics(
      label: 'Price $formatted',
      child: Text(formatted, style: style),
    );
  }
}
