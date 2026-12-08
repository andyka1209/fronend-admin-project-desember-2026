import 'package:material_ui/material_ui.dart';
import 'config/app_theme.dart';
import 'screens/home_screen.dart';

/// Harness QA sementara untuk memeriksa animasi navigasi HomeScreen.
void main() {
  runApp(const _QaApp());
}

class _QaApp extends StatelessWidget {
  const _QaApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}