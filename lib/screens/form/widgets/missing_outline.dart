import 'package:flutter/material.dart';

// Same red as a text field's error border, for sections that are not text fields
class MissingOutline extends StatelessWidget {
  const MissingOutline({super.key, required this.message, required this.child});
  final String? message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    final missing = message != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(missing ? 8 : 0),
      decoration: BoxDecoration(
        border: Border.all(color: missing ? error : Colors.transparent, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
          if (missing) ...[
            const SizedBox(height: 4),
            Text(message!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: error)),
          ],
        ],
      ),
    );
  }
}
