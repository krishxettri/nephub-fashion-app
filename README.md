# NepHub Fashion — Flutter E-Commerce App (`nephubfashion.qa`)

Flutter mobile & web app for **NepHub Fashion Qatar** (Men's, Women's Fashion & Accessories), connected directly to your live **WooCommerce Store API** (`https://nephubfashion.qa/wp-json/wc/store/v1`).

No admin Consumer Keys are embedded in the client app — products, variations, pricing (QAR), coupons, cart sync, and Cash on Delivery checkout run securely via WooCommerce's Store API, while online card/NAPS gateways and account sign-in hand off to `nephubfashion.qa`.

## Features
- **Live WooCommerce Sync:** Real categories, products, images, sizes/colors, variation resolution, stock status, and QAR pricing.
- **Home & Shop:** Editorial hero banner, Qatar trust strip (COD, CR No. 252448, WhatsApp), collection cards, special offers, search, category chips, on-sale filter, and sort sheet.
- **Product Detail:** Image gallery carousel, discount badge, attribute/variation selector, quantity stepper, WhatsApp quick-order, wishlist toggle, and delivery/payment summary.
- **Cart & Coupons:** Persistent cart synced to WooCommerce Store API with live coupon validation and QAR totals.
- **Qatar Checkout:**
  - Qatar municipalities (`Doha`, `Lusail`, `Al Rayyan`, `Al Wakrah`, `Al Khor`, etc.), zone/street/building address, and `+974` phone validation.
  - **Cash on Delivery (COD)** submitted directly via `POST /wc/store/v1/checkout` — automatically triggers WooCommerce's built-in order confirmation emails to both the customer and store admin!
  - **Online Card / NAPS / Apple Pay** opens `https://nephubfashion.qa/checkout/` in-app WebView so any Qatar gateway plugin (**SADAD**, **SkipCash**, **Dibsy**, **MyFatoorah**) added in WordPress works immediately without rewriting the app.
- **Account, Orders & Policies:** WooCommerce My Account WebView (Sign In / Register / Welcome Email), saved App Orders list, **English / Arabic (RTL)** toggle, WhatsApp/Call/Email support, and live links to Privacy Policy, Terms, Exchange/Return, Delivery/Payment, and About Us.

## Project Structure
```text
lib/
  config/      # app_config.dart, app_theme.dart, app_strings.dart (EN/AR)
  models/      # product.dart, cart_models.dart
  providers/   # locale, catalog, cart, wishlist, order providers
  services/    # woocommerce_api.dart, html_utils.dart, external_actions.dart
  screens/     # home, shop, product_detail, cart, checkout, order_success, wishlist, account, orders, webview
  widgets/     # product_card, network_image_view, empty_state
```

## Run & Build
```bash
flutter pub get
flutter analyze
flutter test
flutter run

# Release builds
flutter build apk --release        # Android APK
flutter build appbundle --release  # Google Play AAB
flutter build web --release        # Web build
```

For **iOS**, use the included GitHub Actions workflow (`.github/workflows/build.yml` on `macos-latest`) or build locally on macOS with Xcode.

## Website (`nephubfashion.qa`) Pre-Gateway Checklist
Before applying for your Qatar payment gateway (SADAD / SkipCash / Dibsy / MyFatoorah) once your bank account is active:
1. Delete the placeholder `test` product (`Men's Collection`) and add real Men's & Accessories products.
2. Add a dedicated **Contact Us** page (`/contact-us/`) and display `info@nephubfashion.qa` + social links in the footer.
3. Unify phone numbers (currently `+974 50502165` in footer/WhatsApp vs. `+974 66919255` in policies).
4. Review the *"Store Credit only"* refund clause in Exchange, Return & Refund Policy — allow original-method refunds for defective/undelivered items to meet gateway requirements.
5. Remove leftover WoodMart demo content: Lorem Ipsum in product *Shipping and Delivery* tab, furniture brand carousel (`Vitra`, `Alessi`, etc.), and unsupported footer icons (`PayPal`/`Maestro`/`Amex`).
6. Install an SMTP plugin in WordPress (e.g., WP Mail SMTP + Resend/Brevo) so welcome & order emails never land in spam.
