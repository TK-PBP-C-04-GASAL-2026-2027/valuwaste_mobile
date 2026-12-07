import 'package:flutter/material.dart';

import '../../../core/theme/vw_colors.dart';
import '../data/order_detail.dart';

/// Alur status: Order Match -> Prepare Waste -> Delivery -> Confirm -> Done.
class TrackingSteps extends StatelessWidget {
  const TrackingSteps({super.key, required this.steps});

  final List<TrackingStep> steps;

  @override
  Widget build(BuildContext context) {
    final vw = Theme.of(context).extension<VwColors>()!;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                _Dot(step: steps[i], number: i + 1, colors: vw),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    steps[i].label,
                    style: TextStyle(
                      fontWeight: steps[i].current
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: steps[i].done || steps[i].current
                          ? Theme.of(context).colorScheme.onSurface
                          : vw.muted,
                    ),
                  ),
                ),
                if (steps[i].current)
                  Text('Now', style: TextStyle(fontSize: 13, color: vw.muted)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.step, required this.number, required this.colors});

  final TrackingStep step;
  final int number;
  final VwColors colors;

  @override
  Widget build(BuildContext context) {
    Color background = colors.paper;
    if (step.done) {
      background = colors.ink2;
    } else if (step.current) {
      background = colors.lime;
    }
    final foreground = step.done ? colors.paper : colors.ink2;
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: colors.ink2),
      ),
      child: Text(
        step.done ? '✓' : '$number',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}
