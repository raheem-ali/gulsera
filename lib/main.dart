import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/onboarding.dart';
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
        home: Consumer<Store>(
          builder: (_, s, _) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(a), child: c),
            ),
            child: s.onboarded ? const MainShell(key: ValueKey('shell')) : const OnboardingScreen(key: ValueKey('onb')),
          ),
        ),
      );
}
