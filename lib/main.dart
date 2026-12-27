import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'shell.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = Store();
  await store.load();
  runApp(ChangeNotifierProvider.value(value: store, child: const GulseraApp()));
}

class GulseraApp extends StatelessWidget {
  const GulseraApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Gulsera',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const MainShell(),
      );
}
