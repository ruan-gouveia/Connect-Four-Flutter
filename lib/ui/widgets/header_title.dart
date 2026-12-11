import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';

/// Cabeçalho do jogo com badge rosa levemente inclinado exibindo "Connect 4".
class HeaderTitle extends StatelessWidget {
  const HeaderTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.03,
      child: const NbBox(
        color: NbColors.pink,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Text(
          'Connect 4',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
