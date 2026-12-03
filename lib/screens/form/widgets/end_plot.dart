import 'package:flutter/material.dart';
import '../../../utils/plot_validation.dart';
import '../../../utils/time_format.dart';

sealed class EndPlotChoice {
  const EndPlotChoice();
}

class EndPlotAnyway extends EndPlotChoice {
  const EndPlotAnyway();
}

class GoToMissingField extends EndPlotChoice {
  const GoToMissingField(this.field);
  final String field;
}

// Null means keep editing without jumping anywhere
Future<EndPlotChoice?> showEndPlotMissingDialog(BuildContext context, int plotNumber, List<MissingField> missing) {
  return showDialog<EndPlotChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: Theme.of(ctx).colorScheme.error, size: 32),
      title: Text('Plot $plotNumber is missing ${missing.length == 1 ? 'a value' : '${missing.length} values'}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in missing)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => Navigator.of(ctx).pop(GoToMissingField(item.field)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Icon(Icons.close, size: 20, color: Theme.of(ctx).colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item.label, style: Theme.of(ctx).textTheme.bodyLarge)),
                    Text('Go to', style: Theme.of(ctx).textTheme.labelLarge?.copyWith(color: Theme.of(ctx).colorScheme.primary)),
                    Icon(Icons.chevron_right, color: Theme.of(ctx).colorScheme.primary),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Tap a value to go to it, or end the plot anyway. It will be marked as incomplete and the session can still be submitted.',
            style: Theme.of(ctx).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Keep editing'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: () => Navigator.of(ctx).pop(const EndPlotAnyway()),
          child: const Text('End anyway'),
        ),
      ],
    ),
  );
}

class EndPlotButton extends StatelessWidget {
  const EndPlotButton({super.key, required this.endState, required this.onPressed});
  final String? endState;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      icon: const Icon(Icons.check_circle_outline),
      label: Text(endState == null ? 'End plot' : 'End plot again'),
      onPressed: onPressed,
    );
  }
}

// Shown on a collapsed plot so an unfinished one stands out
class PlotEndStatus extends StatelessWidget {
  const PlotEndStatus({super.key, required this.endState, required this.endTime});
  final String? endState;
  final DateTime? endTime;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (IconData icon, Color color, String label) = switch (endState) {
      plotEnded => (Icons.check_circle, Colors.green.shade700, endTime == null ? 'Ended' : 'Ended ${formatClockTime(endTime!)}'),
      plotEndedIncomplete => (Icons.error, Colors.orange.shade800, 'Ended, values missing'),
      _ => (Icons.radio_button_unchecked, colorScheme.error, 'Not ended'),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
