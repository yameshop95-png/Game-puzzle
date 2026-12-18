# iOS Privacy Manifest — DRAFT content (NO-ANALYTICS-1)

Draft only. No `PrivacyInfo.xcprivacy` is created in this step; the
real file is fixed in the iOS phase, checked against RevenueCat's
own privacy manifest at the pinned SDK version then in use.

- No tracking: `NSPrivacyTracking = false`, no tracking domains,
  no App Tracking Transparency prompt.
- Nothing is linked to the user's identity (no accounts, no direct
  identifiers), and the app carries no analytics, tracking,
  crash-reporting or diagnostics SDK.

## Collected data types (app level)

| Apple data type | Linked | Tracking | Purposes |
|---|---|---|---|
| Purchase History | No | No | App Functionality |
| Device ID (RevenueCat anonymous app user ID) | No | No | App Functionality |

Required Reason API declarations are fixed in the iOS phase against
the pinned SDK versions then in use.

## Draft `PrivacyInfo.xcprivacy` content (2 types)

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
			<string>NSPrivacyCollectedDataTypePurchaseHistory</string>
			<key>NSPrivacyCollectedDataTypeLinked</key>
			<false/>
			<key>NSPrivacyCollectedDataTypeTracking</key>
			<false/>
			<key>NSPrivacyCollectedDataTypePurposes</key>
			<array>
				<string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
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
				<string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
			</array>
		</dict>
	</array>
</dict>
</plist>
```
