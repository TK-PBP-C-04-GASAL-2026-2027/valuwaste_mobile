import 'package:flutter/material.dart';

import '../data/waste_request.dart';

class FulfilmentBar extends StatelessWidget {
  const FulfilmentBar({
    super.key,
    required this.fulfilledKg,
    required this.targetKg,
    required this.percent,
  });

  final double fulfilledKg;
  final double targetKg;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${formatKg(fulfilledKg)} / ${formatKg(targetKg)} kg',
          style: const TextStyle(
            fontSize: 14,
            height: 18 / 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF132B20),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: (percent / 100).clamp(0.0, 1.0).toDouble(),
            minHeight: 6,
            color: const Color(0xFFB9ED83),
            backgroundColor: const Color(0xFFD6DBC4),
            semanticsLabel: 'Fulfilled',
            semanticsValue: '$percent%',
          ),
        ),
      ],
    );
  }
}
