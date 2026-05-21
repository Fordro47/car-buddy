# Car Buddy

Native iOS (SwiftUI) calculator that estimates **true financing cost** for a new or used vehicle: amount financed, monthly payment, total interest, and cash due at signing. All math runs on-device—no accounts, ads, or network calls in this version.

## Requirements

- Xcode 15.4 or newer (recommended)
- iOS 17 deployment target
- Apple Developer Program membership to ship on the App Store

## Open the project

Double-click `CarBuddy.xcodeproj`, choose the **CarBuddy** scheme, select an iPhone simulator or device, then **Run** (`⌘R`).

## Tests

**⌘U** runs unit tests for taxes, fees, APR amortization, and edge cases.

Command line (requires **full Xcode**, not only Command Line Tools):

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
xcodebuild -scheme CarBuddy -destination 'platform=iOS Simulator,name=iPhone 16' test
```

## App Store checklist

- [ ] Set **Team** and unique **Bundle Identifier** in the app target **Signing & Capabilities**.
- [ ] Replace `CarBuddy/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` with your final 1024×1024 artwork (solid color placeholder is fine for local builds; App Store needs a polished icon).
- [ ] Add screenshots for required iPhone sizes in App Store Connect.
- [ ] Complete **App Privacy** in App Store Connect to match `PrivacyInfo.xcprivacy` (no data collection in this build).
- [ ] Write customer-facing **disclaimer**: estimates only; tax rules vary by state; confirm figures with your lender.

## Metadata drafts

**Subtitle:** Know the real cost before you sign  
**Description:** Car Buddy turns price, APR, loan length, taxes, and common fees into a straight answer—how much you’ll pay in total, not just each month. Built for quick what-if checks at the dealership or at home.

## Assumptions in the calculator

- Sales tax is estimated on `(purchase price − trade-in)` for the vehicle portion. Many states work this way; others differ—users should confirm local rules.
- Results are educational estimates, not lending advice.
