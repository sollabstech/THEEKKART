# Connecting THEEKKART to Firebase

The app currently runs on **bundled sample data** so the whole UI is testable
without a backend. Everything is written against the real `firebase_*` /
`cloud_firestore` APIs behind one switch, so going live is a short checklist —
no screen or controller changes.

The seam lives in **`lib/core/constants/app_constants.dart`**:

```dart
static const bool useMockBackend = true;   // ← flip to false when Firebase is ready
```

---

## 1. Create the Firebase project

1. <https://console.firebase.google.com> → **Add project** → name it `theekkart`.
2. **Add an Android app**
   - Package name: **`com.theekkart.customer`** (must match exactly — it is set
     in `android/app/build.gradle.kts`).
   - Download **`google-services.json`** → place it in **`android/app/`**.
3. Upgrade to the **Blaze** plan (required for Phone Auth).

## 2. Run FlutterFire configure

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id>
```

This **overwrites `lib/firebase_options.dart`** with real values and wires the
Gradle `google-services` plugin. Commit the result.

## 3. Enable auth providers

Firebase console → **Authentication → Sign-in method**:

| Provider | Notes |
|---|---|
| **Phone** | Add test numbers while developing. Add your app's **SHA-1 + SHA-256** (`./gradlew signingReport`) under Project Settings → your Android app. |
| **Google** | Enable it; the SHA fingerprints above are also what Google Sign-In needs. Set a support email. |

## 4. Firestore

1. **Firestore Database → Create database** (production mode).
2. Deploy the rules and indexes shipped in this repo:

   ```bash
   npm i -g firebase-tools
   firebase login
   firebase init firestore      # point it at firestore.rules / firestore.indexes.json
   firebase deploy --only firestore:rules,firestore:indexes
   ```

3. Seed the catalogue. Collections the app reads (shapes = the model
   `toMap()` methods in `lib/data/models/`):

   | Collection | Written by | Key fields |
   |---|---|---|
   | `categories` | Admin | `name, slug, iconKey, sortOrder, isActive, productCount` |
   | `products` | Admin | `name, price, mrp, unit, categoryId, categoryName, imageUrl, images[], inStock, isFeatured, isPopular, isBestDeal, isRecentlyAdded, createdAt` |
   | `banners` | Admin | `imageUrl, title, subtitle, actionType, actionValue, sortOrder, isActive` |
   | `offers` | Admin | reserved for Phase 2 |
   | `app_config/general` | Admin | `deliveryCharge, freeDeliveryThreshold, supportPhone, supportWhatsApp, supportEmail, upiId, upiPayeeName, ordersEnabled` |
   | `users/{uid}` | App | `uid, name, phone, email, photoUrl, createdAt, updatedAt` |
   | `users/{uid}/addresses/{id}` | App | see `AddressModel` |
   | `users/{uid}/notifications/{id}` | Cloud Functions / Admin | `title, body, type, orderId, imageUrl, isRead, createdAt` |
   | `orders/{id}` | App creates, Admin updates `orderStatus` | see `OrderModel` |
   | `item_requests/{id}` | App | `userId, customerName, customerPhone, title, description, imageUrl, status, createdAt` |

   `iconKey` values the app knows: `grocery, food, medical, fruits, dairy,
   bakery, other`.

   > The mock catalogue in `lib/data/mock/mock_catalog.dart` is a ready-made
   > seed reference — same field names.

## 5. Storage

- **Storage → Get started.**
- Ask-THEEKKART photos upload to `item_requests/{uid}/{requestId}.jpg`,
  profile photos to `users/{uid}/profile_*.jpg`. Add matching Storage rules
  (owner-only write, public or signed read as you prefer).

## 6. Cloud Messaging

- No console step beyond the project. The app requests the notification
  permission and subscribes to the `all_customers` topic on login.
- When the Admin Panel changes an order's `orderStatus`, send the customer a
  push **and** write a doc to `users/{uid}/notifications` so it shows in the
  in-app centre. The order-tracking screen updates live from the order doc
  itself via a Firestore snapshot listener — no push required for that.

## 7. Flip the switch

```dart
// lib/core/constants/app_constants.dart
static const bool useMockBackend = false;
```

Also drop the real support numbers / UPI id into `app_config/general` (or the
fallback constants in the same file).

```bash
flutter clean && flutter pub get && flutter run
```

## 8. (Optional) Crashlytics

Not wired yet to keep the mock build clean. To add:
`flutter pub add firebase_crashlytics`, then register
`FlutterError.onError` / `PlatformDispatcher.instance.onError` in `main.dart`.
