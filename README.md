# Court Click - Secure eSign & Billing Platform

Court Click is a mobile-first Android application designed to facilitate digital document signing (Vakalatnama/Petitions) and payment collection for advocates and their clients (litigants).

## Key Features

1. **Dual Workspace Viewports**: A workspace role-switching system allowing testing of both Advocate (Initiator) and Litigant (Signatory) flows in a single build.
2. **Interactive Signature Placement Canvas**: Advocates select a signatory, click "Add Sign Box" to drop a signature field onto a mockup of the Vakalatnama PDF, and drag it anywhere on the page using touch gestures.
3. **Smart Placement Validation**: Ensures that every added signatory has at least one signature box placed on the document. Tapping save with missing signature fields triggers a warning bottom sheet listing the unsigned parties.
4. **Billing & Payment Simulation**: A mock payment gateway workflow containing optional add-on checkboxes, a simulated "Processing" loader, and transaction success metadata panels.
5. **Digio Aadhaar e-Sign Simulator**: A multi-step simulated client verification workflow matching the Figma flow (Consent Check, 12-digit Aadhaar validation, 6-digit OTP verification with countdown timer, and PDF download).
6. **Dynamic Dashboard Metrics**: Displays statistics cards and history lists updated via Riverpod.

## Architecture

This project follows Clean Architecture principles by separating the codebase into logical layers:

```text
lib/
├── core/
│   └── constants/     # Centralized color and typography design tokens
├── state/
│   └── app_state.dart # Riverpod global state manager and immutable models
└── features/
    ├── dashboard/     # eSign Dashboard lists, filters, and more options menu drawer
    ├── creator/       # Signatory details form, signatory lists, drag-and-drop signature canvas
    └── signer/        # Details, Vakalat reviewer, payment flows, Aadhaar & OTP verifications
```

### Flow Separation
- **Data/Domain Models**: Signatory, SignatureBox, and DocumentRequest are defined with copy-on-write `copyWith` logic.
- **State Management**: App state notifier tracks request states, coordinates, inputs, and validation details via the Riverpod `appStateProvider`.

## Packages Used

- **`flutter_riverpod` (v2.6.1)**: State management.
- **`google_fonts` (v8.2.0)**: Typography engine (utilizing *Urbanist* for titles and *Inter* for body texts).
- **`uuid` (v4.6.0)**: Generates secure unique identifiers.
- **`intl` (v0.20.3)**: Date formatting and number/currency display.
- **`share_plus` (v13.2.1)**: Invokes native sharing overlays for document links.

## Setup Instructions

### Prerequisites
1. Installed Flutter SDK (Stable Channel)
2. Android Toolchain / Emulator set up

### Run Locally
```bash
flutter pub get
flutter run
```

### Build Release APK
```bash
flutter build apk --release
```

The compiled APK will be located at:
`build/app/outputs/flutter-apk/app-release.apk`
