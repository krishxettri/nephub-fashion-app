# NepHub Fashion — Google Play Store Publishing Kit

Ready-to-paste assets & checklists for publishing **NepHub Fashion** (`qa.nephubfashion.nephub_fashion`) to Google Play Console.

## 1. Store Listing Assets
- **App Icon (`512×512` PNG):** `web/icons/Icon-512.png`
- **Feature Graphic (`1024×500` RGB PNG):** `store_assets/play_store_feature_graphic.png`
- **Phone Screenshots (2–8):** Capture clean screenshots from your phone (`Home`, `Shop`, `Product Detail`, `Cart`, `Order Tracking`, `Account`).
- **Privacy Policy URL:** `https://nephubfashion.qa/privacy-policy/`
- **Website:** `https://nephubfashion.qa`
- **Support Email:** `support@nephubfashion.qa`
- **Support Phone:** `+974 50502165`

## 2. Store Listing Copy

### App Name (max 30 chars)
```text
NepHub Fashion
```

### Short Description (max 80 chars — 74 chars)
```text
Shop Men's, Women's Fashion & Accessories in Qatar with COD & Live Track.
```

### Full Description
```text
Welcome to NepHub Fashion (C.R. No. 252448, Doha, Qatar) — your destination for curated Men's Fashion, Women's Ethnic & Everyday Wear, and Stylish Accessories across Qatar.

WHY SHOP WITH NEPHUB FASHION?
• Live Catalog & Special Offers — Browse new arrivals, seasonal sales, and verified stock in Qatari Riyal (QAR).
• Fast Qatar Delivery — Delivery across Doha, Lusail, Al Rayyan, Al Wakrah, Al Khor, and all municipalities of Qatar.
• Cash on Delivery (COD) — Place orders directly in the app and pay when your parcel arrives.
• Local Payment Ready — Smooth checkout connected directly with nephubfashion.qa.
• Live Order Tracking — Track every stage from Order Placed, Preparing Order, Out for Delivery, to Completed.
• Automatic Email Updates — Instant confirmation and delivery status emails for every order.
• Bilingual App (English & العربية) — Seamless English and Arabic (RTL) experience.
• Direct WhatsApp Support — Tap the WhatsApp tab anytime (+974 50502165) for sizing or delivery help.

7-DAY EXCHANGE POLICY
Exchanges are accepted within 7 days of delivery for size issues or damaged/defective items (unused, unwashed, original tags and packaging intact; exchange only — no cash refunds).

CONTACT US
NepHub Fashion — Doha, Qatar (C.R. No. 252448)
Email: support@nephubfashion.qa
Phone / WhatsApp: +974 50502165
Website: https://nephubfashion.qa
```

## 3. Release Keystore & GitHub Secrets Setup (CRITICAL BACKUP!)

> **WARNING:** Back up `upload-keystore.jks` and its passwords in at least 2 safe places (e.g., private Google Drive + laptop/USB). If lost, you cannot publish updates to the same Google Play app.

1. Generate your release keystore on any computer with Java installed:
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -storetype JKS \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Convert it to base64 (macOS/Linux):
   ```bash
   base64 -w 0 upload-keystore.jks > keystore.b64.txt
   ```
3. In GitHub → `krishxettri/nephub-fashion-app` → **Settings → Secrets and variables → Actions → New repository secret**, add these 4 secrets:
   - `KEYSTORE_BASE64` — contents of `keystore.b64.txt`
   - `KEYSTORE_PASSWORD` — your keystore password
   - `KEY_ALIAS` — `upload`
   - `KEY_PASSWORD` — your key password
4. Re-run **Flutter Build (Android, Web, iOS)** (or push a new commit). The workflow will automatically output a **Play Store-ready signed `app-release.aab`** inside the `nephub-fashion-aab-web` artifact.

## 4. Account Deletion Page (Required by Google Play)
Create a simple page at `https://nephubfashion.qa/delete-account/` with this text:
```text
Account Deletion Request — NepHub Fashion

To permanently delete your NepHub Fashion account and associated personal data, please email support@nephubfashion.qa from your registered email address with the subject "Delete My Account" or message us on WhatsApp (+974 50502165). Requests are processed within 7 business days.
```

## 5. Data Safety Form Summary
- **Data collected:** Name, Email address, Phone number, Physical delivery address (for orders, login, and delivery updates).
- **Encrypted in transit:** Yes (HTTPS).
- **Data sold / shared with third-party ad networks:** No.
- **Users can request deletion:** Yes (`https://nephubfashion.qa/delete-account/`).
