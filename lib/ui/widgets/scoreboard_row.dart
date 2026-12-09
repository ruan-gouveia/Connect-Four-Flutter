import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';

/// Linha com os três cards de placar acumulado: Você, Empates e CPU.
class ScoreboardRow extends StatelessWidget {
  const ScoreboardRow({
    super.key,
    required this.humanWins,
    required this.draws,
    required this.cpuWins,
  });

  final int humanWins;
  final int draws;
  final int cpuWins;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ScoreCard(
            label: 'Você',
            value: humanWins,
            chipColor: NbColors.humanRed,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ScoreCard(label: 'Empates', value: draws),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ScoreCard(
            label: 'CPU',
            value: cpuWins,
            chipColor: NbColors.cpuBlue,
          ),
        ),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.label, required this.value, this.chipColor});

  final String label;
  final int value;
  final Color? chipColor;

  @override
  Widget build(BuildContext context) {
    return NbBox(
      color: NbColors.white,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (chipColor != null) ...[
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: chipColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: NbColors.ink, width: 2.5),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$value',
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
