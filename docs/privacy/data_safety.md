# Data Safety — Google Play declaration table (NO-ANALYTICS-1)

Source of truth for the Play Console **Data safety** section and the
**App content** answers for **PaperFox Jigsaw Puzzles**
(developer **PaperFoxtail**), rewritten in contract NO-ANALYTICS-1
from Part B of the final no-tracking privacy policy (18/12/2026).
The app carries no analytics, tracking, crash-reporting or
diagnostics SDK. Purchase data is still collected: RevenueCat still
collects an anonymous purchase identifier and purchase history, and
this table declares exactly that, and never
claims the app collects nothing at all.

## Collection and security answers

- Data collected or shared: **Yes** (only the purchase data below).
- Encrypted in transit: **Yes** (TLS).
- Account creation: **No**. Sign-in with an external account: **No**.
- Users can request data deletion: **Yes** — deletion URL
  https://paperfoxtail.com/privacy/ (section 9 of the policy:
  email the developer quoting the Google Play order ID beginning
  "GPA.", deleted within 30 days).

## Data types collected (exactly 2)

| Play data type | Collected/Shared | Ephemeral | Required/Optional | Purpose |
|---|---|---|---|---|
| Financial info — Purchase history | Collected, not Shared | No | Required | App functionality |
| Device or other IDs (RevenueCat anonymous app user ID) | Collected, not Shared | No | Required | App functionality |

Every other Play data type is 0. Expected Play preview: "No data
shared with third parties", Financial info + Device or other IDs
collected, encrypted in transit, deletion available.

## App content answers

- Ads: **No** — the app contains no ads.
- Advertising ID: **No** — the app does not access the Android
  Advertising ID; the permissions that would grant access are
  explicitly removed (see the permission table below).
- Privacy policy URL: https://paperfoxtail.com/privacy/
- Data deletion URL: https://paperfoxtail.com/privacy/
- Target audience: 13+.

## Merged-manifest permission table

Contract NO-ANALYTICS-1 section 0.4: this table is the **measured**
release set, never a guessed one. MEASURED_SET_PENDING_CI

Permissions explicitly removed by the app manifest (3) — they must
never reappear in a merged manifest:

| Permission | Why removed |
|---|---|
| `com.google.android.gms.permission.AD_ID` | Would grant Advertising ID access |
| `android.permission.ACCESS_ADSERVICES_AD_ID` | AdServices equivalent of the above |
| `android.permission.ACCESS_ADSERVICES_ATTRIBUTION` | Ad attribution the app does not use |

## Release order (contract section 8)

This 2-type declaration is filed only when the tracking-free build
is the releasing build, in the same Play Console submission as that
release, together with the Store settings privacy URL change to
https://paperfoxtail.com/privacy/ . This step does not touch Play
Console.
