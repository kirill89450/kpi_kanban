import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/kanban_board_page.dart';
import 'providers/kanban_provider.dart';
import 'services/indicators_api.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => KanbanProvider(IndicatorsApi()),
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF080808),
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF111111),
          primary: Color(0xFFE5E5E5),
        ),
        fontFamily: 'Roboto',
      ),
      home: const KanbanBoardPage(),
    );
  }
}
