import 'package:material_ui/material_ui.dart';

import 'screens/gempa_screen.dart';

void main() => runApp(const GempaNusantara());

class GempaNusantara extends StatelessWidget {
  const GempaNusantara({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xff102840);
    return MaterialApp(
      title: 'GempaNusantara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xfff3f6fa),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff1260cd))
            .copyWith(
              primary: const Color(0xff125bc4),
              onSurface: ink,
              surface: Colors.white,
            ),
        dividerColor: const Color(0xffe5ebf2),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xffd6e0ec)),
          ),
        ),
      ),
      home: const GempaScreen(),
    );
  }
}
