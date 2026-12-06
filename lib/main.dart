import 'package:flutter/material.dart';

import 'app.dart';
import 'presentation/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.bootstrap();
  runApp(FirstIntApp(state: state));
}
