import 'package:flutter/material.dart';

import 'data/card_storage.dart';
import 'screens/study_screen.dart';
import 'state/deck_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = DeckController(storage: SharedPrefsCardStorage());
  await controller.init();
  runApp(FlipLearnApp(controller: controller));
}

class FlipLearnApp extends StatelessWidget {
  const FlipLearnApp({super.key, required this.controller});

  final DeckController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlipLearn',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: StudyScreen(controller: controller),
    );
  }
}
