# ColdSnap 🍦

**Inventory & Shipment Management for Ice Cream Suppliers**

A Flutter mobile application for a single ice cream supplier business to manage inventory, scan supply receipts with AI-powered OCR, and create shipments with automated receipt generation.

---

## ✨ Features

| Feature | Status | Description |
|---------|--------|-------------|
| **Home Dashboard** | ✅ Complete | Quick actions: Scan Receipt, Create Shipment |
| **Inventory Management** | ✅ Complete | Real-time Firestore sync, search, categories, stock status |
| **AI Receipt Scanning** | ✅ Complete | Camera/Gallery → Gemini 1.5 Flash OCR → Review → Save |
| **Shipment Creation** | ✅ Complete | Customer → Products → Quantities → Live Total → Review |
| **Receipt Generation** | ✅ Complete | PDF preview, share, download, print |
| **Shipment History** | ✅ Complete | Search, filter by date/customer, detail view |
| **Firebase Auth** | ✅ Complete | Login, Signup, AuthGate, sign-out in More & Settings |
| **Settings** | 🚧 Placeholder | Basic screen only |

---

## 🏗 Architecture

```
lib/
├── main.dart                 # App entry, Firebase init
├── app.dart                  # MaterialApp with theme
├── firebase_options.dart     # Generated Firebase config
├── core/
│   ├── constants/app_constants.dart  # API keys, feature flags
│   ├── theme/                # Lavender design system
│   ├── routing/              # Navigation (bottom nav shell)
│   └── widgets/              # Shared UI components
├── features/
│   ├── auth/                 # Login, Signup, AuthGate
│   ├── home/                 # Dashboard with action cards
│   ├── inventory/            # Product CRUD, search, details
│   ├── scan_receipt/         # Camera, AI OCR, Review flow
│   ├── shipments/            # Create, Review, Preview, History
│   └── receipts/             # Receipt list, detail, PDF
├── models/
│   ├── product.dart          # Product entity + Firestore mappers
│   └── shipment.dart         # Shipment + ShipmentItem + Status
└── services/                 # PDF generation, etc.
```

**Pattern**: Feature-oriented with clean separation (data/domain/presentation)
**State**: setState + Repository pattern (no external state management)
**Backend**: Firebase (Firestore, Auth, Storage)

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.9+
- Firebase project (coldsnap-f87ad)
- Android Studio / Xcode for emulators
- Google AI Studio API key (for Gemini OCR)

### 1. Clone & Install
```bash
git clone <repo>
cd coldsnap
flutter pub get
```

### 2. Configure Firebase
**Android**: ✅ Already configured (`android/app/google-services.json`)

**iOS**: 
1. Download `GoogleService-Info.plist` from Firebase Console → Project Settings → iOS app
2. Place at `ios/Runner/GoogleService-Info.plist`
3. Open `ios/Runner.xcworkspace` in Xcode and verify it's in the Runner target

### 3. Create Firestore Database
1. Firebase Console → **Build → Firestore Database**
2. Click **"Create database"**
3. Choose **"Start in test mode"**
4. Select location (e.g., `us-central1`)
5. Go to **Rules** tab and paste:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /products/{productId} { allow read, write: if true; }
    match /shipments/{shipmentId} { allow read, write: if true; }
    match /receipts/{receiptId} { allow read, write: if true; }
  }
}
```
6. Click **Publish**

### 4. Add Gemini API Key
1. Get key from [Google AI Studio](https://aistudio.google.com/apikey)
2. Edit `lib/core/constants/app_constants.dart`:
```dart
static const String geminiApiKey = 'YOUR_ACTUAL_API_KEY_HERE';
```

### 5. Run
```bash
flutter run
```

---

## 🔑 API Keys & Configuration

| Key | Purpose | Location |
|-----|---------|----------|
| **Gemini API Key** | AI OCR for receipt scanning | `lib/core/constants/app_constants.dart` |
| **Firebase Android** | Android app config | `android/app/google-services.json` ✅ |
| **Firebase iOS** | iOS app config | `ios/Runner/GoogleService-Info.plist` ⚠️ Add yours |
| **Firebase Web** | Not configured | `firebase_options.dart` throws error |

> **Security**: Never commit real API keys. Use `.env` or Firebase Remote Config for production.

---

## 📱 Screens Overview

### Home
Two primary action cards: **Scan Receipt** / **Create Shipment**

### Inventory
- Real-time product list from Firestore
- Search, category badges, stock status (In Stock / Low / Out)
- Add/Edit/Delete products with emoji auto-assignment

### Scan Receipt
1. Camera or Gallery picker
2. **Gemini 1.5 Flash** extracts products, quantities, prices
3. Review/edit screen before saving
4. Adds to Firestore inventory

### Create Shipment
1. Enter customer name
2. Multi-select products from inventory (live search)
3. Set quantities with steppers, see live total
4. Review screen → Confirm (decrements inventory + saves shipment)

### Shipments / Receipts
- Tabbed view: **Shipments** / **Receipts**
- Search, filter by week/month
- Detail view with Share/Download/Print PDF

---

## 🎨 Design System

**Colors**: Lavender palette (`#9B7EBD` primary, `#F8F6FC` background)
**Typography**: Nunito (primary), Quicksand (friendly accents)
**Style**: Soft, friendly, calm, professional, slightly playful
**Icons**: Material Design (rounded), emoji for product illustrations

---

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` | Firebase |
| `google_generative_ai` | Gemini AI OCR |
| `image_picker` | Camera/Gallery |
| `pdf`, `printing` | PDF generation |
| `share_plus` | Cross-platform sharing |
| `google_fonts` | Nunito/Quicksand |
| `intl` | Date/number formatting |

---

## 🧪 Testing

```bash
# Static analysis
flutter analyze

# Unit tests
flutter test

# Integration tests (when added)
flutter test integration_test/
```

---

## 📚 Documentation

- [Setup Guide](docs/SETUP.md) - Detailed Firebase, API keys, iOS/Android
- [Architecture](docs/ARCHITECTURE.md) - Code structure, patterns, data flow
- [Database Schema](docs/DATABASE.md) - Firestore collections, models, relationships
- [Workflows](docs/WORKFLOWS.md) - User flows, sequence diagrams
- [API Keys](docs/API_KEYS.md) - How to obtain and configure all keys

---

## 🗺 Roadmap

- [x] Firebase Auth integration (Login/Signup/AuthGate)
- [ ] Settings screen (logout, business info, backup)
- [ ] Push notifications (low stock, shipment status)
- [ ] Offline support with local cache
- [ ] Product categories management
- [ ] Export data (CSV/Excel)
- [ ] Multi-device sync testing

---

## 📄 License

Private project for single business use.