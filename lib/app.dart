import 'package:flutter/material.dart';
import 'package:connect_four_flutter/core/theme/nb_theme.dart';
import 'package:connect_four_flutter/ui/pages/game_page.dart';
import 'package:connect_four_flutter/ui/pages/splash_gate_page.dart';

class ConnectFourApp extends StatelessWidget {
  const ConnectFourApp({
    super.key,
    this.showSplash = true,
  });

  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Connect 4',
      debugShowCheckedModeBanner: false,
      theme: NbTheme.light,
      home: showSplash ? const AppSplashShell() : const GamePage(),
    );
  }
}
