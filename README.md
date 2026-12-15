# AURA Capsule — Smart Wardrobe & Capsule Lookbook

A cross-platform Flutter mobile application built for the **Mobile Development (RMPFlutter 3301)** Capstone Project Defense at Narxoz University. **AURA Capsule** helps users curate a capsule wardrobe from live fashion categories, calculate capsule budgets, attach offline styling notes, and unlock VIP stylist privileges.

## Key Features & Architecture

### 1. Clean Modular Architecture
- `lib/core/` — Light (`Cream Silk`) & Dark (`Midnight Velvet`) Material 3 themes (`app_theme.dart`) and declarative `GoRouter` configuration with Deep Linking (`app_router.dart`).
- `lib/models/` — Type-safe data models (`Product` with safe `(json['price'] as num).toDouble()` parsing and `CapsuleItem` with JSON serialization).
- `lib/services/` — Live REST API client (`api_service.dart`) and local/encrypted disk persistence (`storage_service.dart`).
- `lib/providers/` — Centralized state management with `Provider` (`ThemeProvider`, `CatalogProvider`, `CapsuleProvider`).
- `lib/screens/` — 4 connected screens (`CatalogScreen`, `ProductDetailScreen`, `CapsuleScreen`, `ProfileScreen`).
- `lib/widgets/` — Reusable UI components (`ProductCard`, `CapsuleBadgeButton`, `CatalogLoadingView`, `CatalogErrorView`).

### 2. Networking & REST API
- Fetches real-time fashion items across 5 capsule categories (`womens-bags`, `womens-jewellery`, `sunglasses`, `womens-dresses`, `womens-shoes`) from DummyJSON REST API.
- Explicit UI states: **Loading Spinner** → **Success Feed** → **Error Screen with Retry** on network disconnection.

### 3. Offline Persistence & Kill App Recovery
- **Pre-loaded Theme:** Saved Dark/Light mode is read from `SharedPreferences` before `runApp()`.
- **Offline Capsule Cache:** Saved pieces, quantities, and personal styling notes are serialized with `jsonEncode` and restored cleanly after force-quitting the app.

### 4. Extra Credit Features
- **Encrypted Keystore (`flutter_secure_storage`):** Stores the VIP stylist passcode (`AURA-VIP-2026`) in Android Keystore to unlock a 15% capsule discount.
- **Deep Linking:** Supports custom URI scheme `narxoz://store/product/:id`.
- **Debounced Search:** Real-time search across titles, brands, and categories with a 400ms debounce timer.
- **Custom Branding:** Custom app launcher icon and native splash screen via `flutter_launcher_icons` and `flutter_native_splash`.

## Getting Started

```bash
flutter pub get
flutter run