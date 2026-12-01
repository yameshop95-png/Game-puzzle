# iOS Privacy Manifest — DRAFT content (S4-02)

Draft only. The real `ios/Runner/PrivacyInfo.xcprivacy` file is
created in the iOS phase, when an iOS build exists to verify it
against (verdict Đ6). This document fixes the **content** now,
mirroring the Android Data Safety declaration in
`data_safety.md` as amended by verdict `7303244669`:

- No tracking: `NSPrivacyTracking = false`, no tracking domains,
  no App Tracking Transparency prompt.
- Nothing is **linked to the user's identity** (the app has no
  accounts and never collects direct identifiers).
- **Coarse Location** is declared (Google Analytics derives a
  coarse location from the connection IP — same basis as the
  Android "Approximate location" row).
- **Purchase History** carries **two** purposes: App Functionality
  and Analytics (RevenueCat guidance + GA's automatically
  collected in-app purchase event).
- Firebase and RevenueCat ship their own privacy manifests inside
  their SDKs; the app-level file declares only the data the app
  itself uses through them.

## Collected data types (app level)

| Apple data type | Linked | Tracking | Purposes |
|---|---|---|---|
| Coarse Location | No | No | Analytics |
| Purchase History | No | No | App Functionality, Analytics |
| Device ID (App Instance ID, Firebase Installation ID) | No | No | Analytics |
| Product Interaction (app events + SDK automatic events) | No | No | Analytics |

Required Reason API declarations are fixed in the iOS phase
against the pinned SDK versions then in use (Flutter engine,
Firebase, RevenueCat each declare their own API reasons in their
bundled manifests).

## Draft `PrivacyInfo.xcprivacy` content

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>NSPrivacyTracking</key>
	<false/>
	<key>NSPrivacyTrackingDomains</key>
	<array/>
	<key>NSPrivacyCollectedDataTypes</key>
	<array>
		<dict>
			<key>NSPrivacyCollectedDataType</key>
			<string>NSPrivacyCollectedDataTypeCoarseLocation</string>
			<key>NSPrivacyCollectedDataTypeLinked</key>
			<false/>
			<key>NSPrivacyCollectedDataTypeTracking</key>
			<false/>
			<key>NSPrivacyCollectedDataTypePurposes</key>
			<array>
				<string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
			</array>
		</dict>
		<dict>
			<key>NSPrivacyCollectedDataType</key>
			<string>NSPrivacyCollectedDataTypePurchaseHistory</string>
			<key>NSPrivacyCollectedDataTypeLinked</key>
			<false/>
			<key>NSPrivacyCollectedDataTypeTracking</key>
			<false/>
			<key>NSPrivacyCollectedDataTypePurposes</key>
			<array>
				<string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
				<string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
			</array>
		</dict>
		<dict>
			<key>NSPrivacyCollectedDataType</key>
			<string>NSPrivacyCollectedDataTypeDeviceID</string>
			<key>NSPrivacyCollectedDataTypeLinked</key>
			<false/>
			<key>NSPrivacyCollectedDataTypeTracking</key>
			<false/>
			<key>NSPrivacyCollectedDataTypePurposes</key>
			<array>
				<string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
			</array>
		</dict>
		<dict>
			<key>NSPrivacyCollectedDataType</key>
			<string>NSPrivacyCollectedDataTypeProductInteraction</string>
			<key>NSPrivacyCollectedDataTypeLinked</key>
			<false/>
			<key>NSPrivacyCollectedDataTypeTracking</key>
			<false/>
			<key>NSPrivacyCollectedDataTypePurposes</key>
			<array>
				<string>NSPrivacyCollectedDataTypePurposeAnalytics</string>
			</array>
		</dict>
	</array>
</dict>
</plist>
```
