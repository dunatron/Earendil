// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:zylvani_ui/zylvani_ui.dart';

import 'screens/transparency_explorer_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EarendilApp());
}

class EarendilApp extends StatefulWidget {
  const EarendilApp({super.key});

  @override
  State<EarendilApp> createState() => _EarendilAppState();
}

class _EarendilAppState extends State<EarendilApp> {
  bool _isDarkMode = true;

  @override
  Widget build(BuildContext context) {
    final zTheme = _isDarkMode
        ? ZylvaniThemeData.monoDark()
        : ZylvaniThemeData.monoLight();

    return ZylvaniTheme(
      data: zTheme,
      child: MaterialApp(
        title: 'Earendil — Company & People Transparency Graph',
        debugShowCheckedModeBanner: false,
        theme: zTheme.toMaterialTheme(),
        home: TransparencyExplorerScreen(
          isDarkMode: _isDarkMode,
          onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
        ),
      ),
    );
  }
}
