# Court Click - Secure eSign & Billing Platform

Court Click is a mobile-first Flutter application designed to facilitate digital document signing (Vakalatnama/Petitions) and payment collection for advocates (creators/initiators) and their clients (signatories/litigants).

---

## 🏗️ Architecture & Code Structure

The project follows clean architecture principles, separating core concerns, global state, and feature modules into independent directory trees under `lib/`.

```text
lib/
├── core/
│   ├── constants/             # Centralized design tokens (Colors, Typography)
│   └── widgets/               # Globally reusable layout components
├── state/
│   └── app_state.dart         # Global application state management (Riverpod) and domain models
└── features/
    ├── creator/               # Advocate/Initiator flows (Signatory setup, Signature canvas placement)
    ├── signer/                # Litigant/Signatory flows (Vakalat review, payment sheets, Aadhaar verification)
    └── dashboard/             # Dashboard home, status tab controllers, and options drawer
        ├── dashboard_screen.dart  # Main coordinator screen for the eSign dashboard
        └── widgets/           # Modularized dashboard widget components
```

### Core Architecture Layers

#### 1. Core Module (`lib/core/`)
Holds styling systems and shared widgets used across multiple features.
*   **`constants/colors.dart`**: Curated, unified HSL-tailored colors, dark backgrounds, and status-colored highlights.
*   **`constants/typography.dart`**: Google Fonts configurations (`Urbanist` for titles and headliners, `Inter` for clean body layout).
*   **`widgets/purple_app_bar.dart`**: Custom reusable appBar element showing screen titles.

#### 2. State & Domain (`lib/state/app_state.dart`)
Houses core models and manages application business logic utilizing **Riverpod**.
*   **Data Models**:
    *   `Signatory`: Represents the signing party (advocate, litigant, or respondent) with contact details.
    *   `SignatureBox`: Holds coordinates and page indexes for drag-and-drop signature boxes placed on the Vakalat PDF canvas.
    *   `DocumentRequest`: Stores metadata about draft, pending, signed, or failed digital document requests.
*   **State Management (`appStateProvider`)**:
    *   `AppStateNotifier` (extending `StateNotifier<AppStateData>`): Central controller overseeing draft resets, document request state modifications, payment status trackers, and eSign Aadhaar verification logs.

#### 3. Feature Modules (`lib/features/`)

*   **`creator/` (Advocate Workflow)**:
    *   `signatory_details_screen.dart`: Form capturing details (Name, Company, Email, Phone) of a party.
    *   `signatory_list_screen.dart`: Displays the list of signatories assigned to the current draft document.
    *   `signature_placement_screen.dart`: Drag-and-drop gesture canvas where the advocate visually places signature fields onto a mockup Vakalat template.
    *   `creator_success_screen.dart`: Interactive celebratory screen shown on successfully creating a request.
*   **`signer/` (Litigant Workflow)**:
    *   `invitation_details_screen.dart`: Details panel summarizing the signing invitation, fees, and parties.
    *   `document_review_screen.dart`: Displays the Vakalat template, overlaying signature boxes at precise coordinates where the litigant taps to sign.
    *   `payment_bottom_sheet.dart`: Simulated checkout bottom sheet detailing core/optional billing items.
    *   `aadhaar_verification_modal.dart` & `otp_verification_modal.dart`: Simulator replicating the Digio Aadhaar verification flow (Aadhaar lookup, consent screen, 6-digit OTP prompt with countdown timer).
    *   `signer_success_modal.dart`: Success feedback widget confirming signatures and payments.
*   **`dashboard/` (General Navigation)**:
    *   `dashboard_screen.dart`: Manages page indexing and tabs selector filter parameters.
    *   `widgets/` (Refactored widgets):
        *   `add_case_button.dart`: Resets draft values and takes advocates to cases creation setup.
        *   `dashboard_bottom_nav_bar.dart`: Bottom utility navigation with badge counts notifying pending document requests.
        *   `dashboard_empty_state.dart`: Standardized layout shown when list requests are empty.
        *   `dashboard_header.dart`: Top heading bar containing title information and option buttons.
        *   `document_request_card.dart`: Individual interactive card representing a request.
        *   `document_request_list.dart`: List mapping and laying out request cards.
        *   `more_options_content.dart`: Slide-up options list including premium upgrade cards.
        *   `status_filters.dart`: Filter pills (Signed, Pending, Failed) for requests.
        *   `tab_selector.dart`: Horizontal selector tabs ("All", "Drafts", "eSign Requests").

---

## 🛠️ Setup Instructions

### Prerequisites
1. Installed **Flutter SDK** (Stable Channel)
2. Android/iOS Toolchain, Emulator/Simulator, or a physical device connected

### 1. Install Dependencies
Run from the root of `/courtclick` project:
```bash
flutter pub get
```

### 2. Run Locally
To run in debug mode on your active emulator/device:
```bash
flutter run
```

### 3. Build Production Releases
To compile the standalone production bundle:
*   **Android (APK)**:
    ```bash
    flutter build apk --release
    ```
    The output APK will be placed in: `build/app/outputs/flutter-apk/app-release.apk`
*   **iOS**:
    ```bash
    flutter build ios --release
    ```

### 4. Running Tests
To run unit and widget test cases:
```bash
flutter test
```

---

## 📦 Packages Used

The application utilizes these curated dependencies:
*   **`flutter_riverpod` (v2.6.1)**: Reactive state management keeping screens in sync with repository/domain models.
*   **`google_fonts` (v8.2.0)**: Typeface engine loading font weights.
*   **`uuid` (v4.6.0)**: Generation of identifiers for document requests and signatory indices.
*   **`intl` (v0.20.3)**: Date/time styling and currency formatting.
*   **`share_plus` (v13.2.1)**: Provides document invitation sharing widgets.
