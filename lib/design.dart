/// Which look the app is built with. Pick it at build time:
///   flutter build apk --dart-define=DESIGN=minimal   (black and stone, Outfit font)
///   flutter build apk --dart-define=DESIGN=classic   (white and burgundy, DM Sans font)
///   flutter build apk --dart-define=DESIGN=arobix    (light, bold headings, pill buttons, Inter)
///   flutter build apk --dart-define=DESIGN=zyra      (dark, curved category arc, Inter)
///   flutter build apk --dart-define=DESIGN=hollin    (white, pastel tiles, floating pill nav, live API catalogue)
/// arobix and zyra have their own home, product, onboarding, account and footer.
/// Every other screen uses the classic look in Gulsera colours.
const kDesign = String.fromEnvironment('DESIGN', defaultValue: 'minimal');
const bool kMinimal = kDesign == 'minimal';
const bool kClassic = !kMinimal;
const bool kArobix = kDesign == 'arobix';
const bool kZyra = kDesign == 'zyra';
const bool kHollin = kDesign == 'hollin';
const bool kNewLook = kArobix || kZyra || kHollin;
const String kFont = kMinimal ? 'Outfit' : (kNewLook ? 'Inter' : 'DM Sans');
