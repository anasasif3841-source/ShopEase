# ShopEase — Flutter E-Commerce Application

A modern Flutter-based e-commerce application built with **Clean Architecture, BLoC/Cubit state management, and local data persistence**. ShopEase provides product discovery, search and filtering, wishlist management, shopping cart, address management, Cash on Delivery checkout, and local order tracking.

---

## Overview

ShopEase is designed to demonstrate a structured, maintainable Flutter application with a feature-based architecture. It retrieves product data from the DummyJSON API and stores shopping information locally using Hive.



## Features

### Product Catalogue
- Browse products from the DummyJSON API.
- View product details, images, ratings, and categories.
- Search products by name.
- Filter by category, price, and minimum rating.
- Sort products by price and rating.
- Featured products and new arrivals sections.

### Shopping Experience
- Add products to the cart.
- Increase or decrease product quantities.
- Automatically calculate cart totals.
- Add and remove products from the wishlist.
- Save cart and wishlist data locally.
- Apply supported coupon codes, including `SAVE10` and `WELCOME15`.

### Checkout and Orders
- Cash on Delivery checkout.
- Add, edit, select, and delete delivery addresses.
- Save orders locally on the device.
- View order history and order details.
- Display a local order status timeline.

### UI and Performance
- Light and dark themes.
- Responsive product grid.
- Collapsible search and filter panel.
- Cached network images.
- Shimmer loading placeholders.
- Hero transitions and animated cart feedback.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI |
| Dart | Application programming language |
| flutter_bloc / Cubit | State management |
| Dio | API communication |
| DummyJSON | Demo product data |
| Hive | Local data persistence |
| get_it | Dependency injection |
| GoRouter | Navigation and routing |
| CachedNetworkImage | Image caching |
| Shimmer | Loading placeholders |

---

## Architecture

The project follows a feature-based Clean Architecture structure.

```text
lib/
├── core/
│   ├── config/
│   ├── network/
│   ├── router/
│   └── theme/
│
├── features/
│   ├── products/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── cart/
│   ├── wishlist/
│   ├── checkout/
│   └── orders/
│
└── injection/
```

Each feature keeps its data, business logic, and presentation code organized separately.

---

## Requirements

- Flutter SDK (project developed with Flutter 3.50.0).
- Dart SDK compatible with the installed Flutter version.
- Android SDK for Android builds.
- Google Chrome for web development and testing.
- Internet connection for loading products from DummyJSON.

## Installation and Setup

Clone the repository:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Open the project directory:

```bash
cd shopease
```

Install dependencies:

```bash
flutter pub get
```

Run the application in Chrome:

```bash
flutter run -d chrome
```

Run on an available Android device:

```bash
flutter run
```

---

## Quality Checks and Build

Analyze the project:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

Build the Android release APK:

```bash
flutter build apk --release
```

The generated APK is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Screenshots 
**Light mood**
[ligh mood](Screenshots/light.JPG)
**Dark mood**

[dark mood](Screenshots/dark.JPG)

**demo vedio**
**Demo Video:** https://drive.google.com/file/d/1CPena7mDhiy0s7egXy7dPkRn2AslARL6/view?usp=sharing

---

## Current Implementation Scope and Limitations

- Product catalogue data comes from the public DummyJSON demo API.
- An internet connection is required to load product data.
- Cart, wishlist, addresses, and orders are stored locally using Hive.
- Local data is not synchronized between devices.
- No user authentication or cloud database is implemented.
- Checkout currently supports Cash on Delivery only.
- Stripe payments and server-side PaymentIntents are not implemented.
- Order timeline is a local demonstration; it is not connected to a courier or live fulfilment service.
- Deep-link behavior should be verified before claiming it as a completed feature.

---



## Project Information

**Project Name:** ShopEase  
**Platform:** Flutter  
**Architecture:** Feature-Based Clean Architecture  
**State Management:** BLoC / Cubit  
**Storage:** Hive Local Database  
**Checkout:** Cash on Delivery  
**Product API:** DummyJSON
