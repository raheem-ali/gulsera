# Gulsera app (Android + iOS)

Flutter app for the Gulsera women's fashion marketplace. Same layout as the Solamo app
(header with search, floating footer, photo banners, product rows), in the Gulsera brand
colours (burgundy #790D36, pink #D81B60, blush #FCE4EC).

## What's inside
- **Home**: header with logo, city, wishlist and bag; search; main menu chips from the client sheet
  (Unstitched, Ready to Wear, Luxury Pret, Formal Wear, Western Wear, Modest Wear, Sale);
  hero slides; shop by category; new arrivals; sale; category shelves; shop by occasion; boutiques.
- **Categories**: every sheet category that has products, with its sub-categories.
- **Product list**: sub-category chips, sort, and the sheet filters (Price, Size, Colour, Fabric,
  Stitched/Unstitched, Number of pieces, Occasion, Season, In stock).
- **Product page**: photos, colour, size, quantity, delivery charge for the chosen city
  (set per shop), details, shop card, similar items.
- **Bag + checkout**: grouped by shop, each shop's own delivery charge, cash or card on delivery.
- **Account**: orders, wishlist, delivery city, boutiques, become a seller, help.

## Data
`lib/data.dart` is the same sample catalogue as the website (`lib/gulsera/data.ts`).
Bag, wishlist, city and orders are saved on the phone. There is no backend yet: when the API is
ready, replace `data.dart` with API calls and send orders to it in `Store.placeOrder`.

## Build
    flutter pub get
    flutter build apk --release --target-platform android-arm64   # APK for testing
    flutter build appbundle --release                              # Play Store (needs a release key)

App id: `pk.gulsera.app` (Android and iOS). iOS needs a Mac or Codemagic.

## Two designs

The app has two looks, picked at build time:

- `flutter build apk --dart-define=DESIGN=minimal`: black and stone, Outfit font, floating black menu (default).
- `flutter build apk --dart-define=DESIGN=classic`: white and burgundy, DM Sans font, flat bottom bar.

Both show a 3-slide onboarding on first launch, sliding category tabs on Home, and a sliding menu highlight. The GitHub workflow builds both APKs on every push to `gulsera-app`. Both use the same app id, so installing one replaces the other.
