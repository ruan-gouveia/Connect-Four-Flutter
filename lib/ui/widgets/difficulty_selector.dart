import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/models/cpu_difficulty.dart';
import 'package:connect_four_flutter/ui/widgets/nb_button.dart';

/// Barra seletora de dificuldade da CPU (Fácil, Médio e Difícil).
class DifficultySelector extends StatelessWidget {
  const DifficultySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final CpuDifficulty selected;
  final ValueChanged<CpuDifficulty> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < CpuDifficulty.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: NbButton(
              label: CpuDifficulty.values[i].label,
              color: selected == CpuDifficulty.values[i]
                  ? NbColors.board
                  : NbColors.white,
              depth: 4,
              fontSize: 14,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              onTap: () => onChanged(CpuDifficulty.values[i]),
            ),
          ),
        ],
      ],
    );
  }
}
