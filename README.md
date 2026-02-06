# Bitcoin Wallet

SwiftUI app for tracking a BTC portfolio across BTC, ZAR, USD, and AUD with
real‑time rates from Fixer (apilayer).

## Architecture
The app uses Clean Architecture + MVVM:
- **Domain**: pure models and use cases. No UI or networking dependencies.
- **Data**: API clients, DTOs, repositories, caching, and local storage.
- **Presentation**: SwiftUI views and view models, formatting, UI state.

### Dependency injection
Dependencies are built in `AppContainer` and injected into the `WalletViewModel`.
This keeps the view model testable and makes it easy to swap mocks in unit/UI tests.

### Folder structure (high level)
- `BitCoinWallet/Domain`
- `BitCoinWallet/Data`
- `BitCoinWallet/Presentation`

## Setup
- Requires Xcode 15+ and iOS 15.0+ deployment target.
- Create `Secrets.xcconfig` (ignored by git) with:

```
FIXER_API_KEY = <your_api_key>
INFOPLIST_KEY_FIXER_API_KEY = $(FIXER_API_KEY)
```

## API usage
- Base URL: `https://api.apilayer.com/exchangerates_data`
- Auth: API key must be sent in the `apikey` header (not query params).
- Endpoints used:
  - `latest` for BTC → ZAR/USD/AUD rates.
  - `fluctuation` for day‑to‑day change indicators.
- Caching is applied to limit API calls (latest: ~30 min, fluctuation: ~12 hours).

## Build & Run
- Open `BitCoinWallet.xcodeproj` in Xcode.
- Select the `BitCoinWallet` scheme and run on simulator/device.

## Tests
- Unit tests: `BitCoinWalletTests`
- UI tests: `BitCoinWalletUITests`
- Run from Xcode test navigator or `Product > Test`.

## Deployment readiness
Extra steps recommended before production release:
- Add `Secrets.xcconfig.example`, validate `FIXER_API_KEY` presence, and define
  a safe missing‑key experience in Release builds.
- Set `IPHONEOS_DEPLOYMENT_TARGET` to `15.0` in project settings.
- Add retry with exponential backoff and explicit rate‑limit messaging.
- Show “last cached” data with timestamp and robust offline handling.
- Keep ATS defaults; verify TLS and certificate requirements.
- Add structured logging + crash reporting for Release builds.
- Externalize strings and verify locale‑correct currency formatting.
- Improve accessibility (VoiceOver, dynamic type, contrast checks).
- Expand tests (repository caching, mapping, UI input validation).
- Configure CI to run tests + release build validation.
- Prepare App Store assets (icons, screenshots) and privacy disclosures.

