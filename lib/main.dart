import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'api.dart';
import 'design.dart';
import 'screens/arobix.dart';
import 'screens/onboarding.dart';
import 'screens/zyra.dart';
import 'data.dart';
import 'shell.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Hollin shows the live catalogue from api.gulsera.com; the sample one stays if offline.
  if (kHollin) await startLiveCatalogue(); // instant: saved catalogue now, fresh one in the background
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
        home: _preview ?? Consumer<Store>(
          builder: (_, s, _) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(a), child: c),
            ),
            child: s.onboarded ? const MainShell(key: ValueKey('shell')) : (kArobix ? const ArobixOnboarding(key: ValueKey('onb')) : (kZyra ? const ZyraOnboarding(key: ValueKey('onb')) : const OnboardingScreen(key: ValueKey('onb')))),
          ),
        ),
      );
}

/// Screenshot helper for design reviews: --dart-define=PREVIEW=product|explore|account.
/// Empty in real builds, so the app starts normally.
const _previewName = String.fromEnvironment('PREVIEW');
Widget? get _preview => switch (_previewName) {
      'product' => kArobix ? ArobixProduct(products[2], heroTag: 'pv') : ZyraProduct(products[2], heroTag: 'pv'),
      'explore' => const ZyraExplore(),
      'account' => const ArobixAccount(),
      _ => null,
    };
