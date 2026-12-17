# Data Safety — Google Play declaration table (S4-02)

Source of truth for the Play Console **Data safety** section and the
**App content** answers for **PaperFox Jigsaw Puzzles**
(developer **PaperFoxtail**). Prepared in contract S4-02 from the
data inventory in gate comment `7303035756` as amended by the Opus
verdict `7303244669`. Paul enters these answers in Play Console;
this table is what he copies from.

## Data types collected

Every row: **Collected = Yes**, **Shared = No** (Firebase,
RevenueCat and Google Play act as service providers processing data
on the developer's behalf — transfers to service providers are not
"sharing" under Play policy), **Encrypted in transit = Yes**,
**Ephemeral = No**, **Required** (not optional for the user),
unless a row says otherwise.

| Play data type | What it is in this app | Purpose(s) |
|---|---|---|
| Approximate location | Coarse location (city, region and country) that Google Analytics derives from the connection IP address. The app requests no location permission and never accesses GPS. | Analytics |
| Device or other IDs | **App Instance ID** (Firebase Analytics installation identifier) and **Firebase Installation ID** (FID — see the FID finding below) | Analytics |
| App interactions | The app's analytics events and the events the Firebase SDK collects automatically (full inventory below) | Analytics |
| Purchase history | Pack purchases and restores processed by Google Play Billing and RevenueCat (product ID, transaction state, RevenueCat app user ID not linked to the user's identity). The app never sees payment card or Google account details. | App functionality, Analytics |

No other Play data types are collected: no personal info (no
accounts, names, or email addresses), no financial info beyond
purchase history, no precise location, no photos, contacts,
messages, health, or audio data.

### Event inventory behind "App interactions"

App-sent events (locked in contract S4-01 §3; parameter keys are
the complete set — `theme_id`, `image_id`, `mode`, `grid_size`,
`duration_seconds`, `product_id`):

| Event | Parameter keys |
|---|---|
| `app_open` | — |
| `theme_selected` | `theme_id` |
| `puzzle_start` | `image_id`, `theme_id`, `mode`, `grid_size` (jigsaw only) |
| `puzzle_complete` | `image_id`, `theme_id`, `mode`, `grid_size` (jigsaw only), `duration_seconds` |
| `paywall_view` | — |
| `purchase` | `product_id` |
| `restore` | — |

SDK automatically collected events (Firebase Analytics):
`first_open`, `session_start`, `user_engagement`, `screen_view`,
`in_app_purchase`. The `in_app_purchase` event carries the product
ID and price as measured by Google; the app's own `purchase` event
carries only `product_id` (contract S4-01 forbids value/currency
parameters on it).

### FID finding (verdict Đ3)

Checked against the actual build inputs on main `91e5cf1c`:

- `pubspec.lock` contains **no** `firebase_installations` Dart
  package.
- The Android side of `firebase_analytics` 13.1.0 (pub cache,
  `android/build.gradle`) declares
  `implementation 'com.google.firebase:firebase-analytics'` against
  the Firebase BoM pinned by `firebase_core` 5.2.0. The
  firebase-analytics Android SDK depends on
  `firebase-installations` at runtime — the SDK maintains a
  Firebase Installation ID (FID) for the installation.

Conclusion: **FID is present at runtime**, so "Device or other IDs"
declares both the App Instance ID and the Firebase Installation
ID.

### Conditions behind "Shared = No"

Shared = No is only accurate while all of the following hold
(Paul's Analytics-side tasks, recorded in contract S4-02):

- Google signals is turned **off** in Google Analytics.
- Data sharing settings in Google Analytics are turned **off**.
- Analytics is **not** linked to Google Ads or any advertising
  product.

## Security practices (Play questions)

- Data is encrypted in transit: **Yes** (TLS for all SDK traffic).
- Users can request data deletion: **Yes** — purchase data held by
  RevenueCat can be deleted on request: the user emails the
  developer (contact in `privacy_policy.md`) quoting the Google
  Play order ID (the code beginning with "GPA.") so the purchase
  record can be located, and the associated purchase data is then
  deleted. Analytics data is held against installation
  identifiers that are not linked to the user's identity and
  cannot be traced back to an individual user. See
  `privacy_policy.md`, "Data retention and deletion".
- Account creation: the app offers **no account creation**, so no
  account-deletion URL is required.

## App content answers

- Ads: **No** — the app contains no ads.
- Advertising ID: **No** — the app does not access the Android
  Advertising ID (see the permission table below).
- Privacy policy URL: https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy
- Target audience: 13+.

## Merged-manifest permission table

From the merged manifest verified in CI for S4-01 (run
46588554729; the S4-03 release build must re-verify the same table
against the release `.aab` with bundletool).

Permissions present in the merged manifest (7):

| Permission | Source / why |
|---|---|
| `android.permission.INTERNET` | SDK network access (analytics, purchases) |
| `android.permission.ACCESS_NETWORK_STATE` | Firebase Analytics |
| `android.permission.WAKE_LOCK` | Firebase / Play services internals |
| `com.google.android.finsky.permission.BIND_GET_INSTALL_REFERRER_SERVICE` | Play install referrer |
| `com.android.vending.BILLING` | Google Play Billing (RevenueCat) |
| `com.paperfox.game_puzzle.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX, app-scoped |
| `android.permission.VIBRATE` | SNAP-1 snap haptic, normal, no data |

Permissions explicitly removed by the app manifest in S4-01 (3) —
they must never reappear in a merged manifest:

| Permission | Why removed |
|---|---|
| `com.google.android.gms.permission.AD_ID` | Would grant Advertising ID access |
| `android.permission.ACCESS_ADSERVICES_AD_ID` | AdServices equivalent of the above |
| `android.permission.ACCESS_ADSERVICES_ATTRIBUTION` | Ad attribution the app does not use |
