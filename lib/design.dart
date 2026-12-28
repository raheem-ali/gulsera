/// Which look the app is built with. Pick it at build time:
///   flutter build apk --dart-define=DESIGN=minimal   (black and stone, Outfit font)
///   flutter build apk --dart-define=DESIGN=classic   (white and burgundy, DM Sans font)
const kDesign = String.fromEnvironment('DESIGN', defaultValue: 'minimal');
const bool kMinimal = kDesign != 'classic';
const bool kClassic = !kMinimal;
const String kFont = kMinimal ? 'Outfit' : 'DM Sans';
