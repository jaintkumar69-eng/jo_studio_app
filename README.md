# JO Studio — Flutter E-Commerce App

A full-stack mobile e-commerce application built with Flutter and Firebase.

## 📱 Screenshots
<!-- Add your screenshots here -->

## ✨ Features

### Customer Side
- Browse products with 3-level category filtering (Category → Subcategory → Type)
- Sidebar navigation drawer
- Real-time product search
- Wishlist and shopping cart
- Order placement and tracking
- Dark/Light theme support

### Admin Panel
- Complete product management (add, edit, delete)
- Dynamic 3-level category management
- Order management
- User management
- Image uploads via Cloudinary

### Authentication
- Firebase Authentication (email/password)
- Role-based access (Admin vs User)
- Forgot password support

## 🛠️ Tech Stack

| Technology | Usage |
|---|---|
| Flutter & Dart | Cross-platform mobile UI |
| Firebase Auth | Authentication & role management |
| Cloud Firestore | Real-time NoSQL database |
| Firebase Storage | File storage |
| Cloudinary | Product image hosting |
| GetX | State management & navigation |
| Get Storage | Local storage |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.x+)
- Firebase project set up
- Cloudinary account

### Setup

1. **Clone the repo**
```bash
git clone https://github.com/YOUR_USERNAME/jo-studio.git
cd jo-studio
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Firebase setup**
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Enable Authentication (Email/Password)
   - Enable Firestore Database
   - Run `flutterfire configure` and add the generated `firebase_options.dart` to `lib/`
   - Add `google-services.json` to `android/app/`

4. **Cloudinary setup**
   - Create a free account at [cloudinary.com](https://cloudinary.com)
   - Create `lib/service/cloudinary_service.dart` with your cloud name and upload preset

5. **Run the app**
```bash
flutter run
```

## 📂 Project Structure

```
lib/
├── controllers/       # GetX controllers (auth, cart, products, etc.)
├── models/            # Data models (Product, Category, Order, etc.)
├── screen/
│   ├── admin/         # Admin panel screens
│   ├── auth flow/     # Login, signup, splash
│   ├── main app/      # Customer-facing screens
│   └── user/          # User account screens
├── service/           # Firebase & Cloudinary services
├── utils/             # App text styles, constants
└── widgets/           # Reusable widgets (drawer, custom fields)
```

## 🔐 Security Notes
- `firebase_options.dart` and `google-services.json` are excluded from this repo
- Never commit your Cloudinary API secret or Firebase credentials
- Set up Firestore security rules before production

## 📄 Firestore Security Rules
See `firestore.rules` in the root for the complete ruleset.

## 🙏 Built With
- [Flutter](https://flutter.dev)
- [Firebase](https://firebase.google.com)
- [GetX](https://pub.dev/packages/get)
- [Cloudinary](https://cloudinary.com)

---

Built as a first Flutter project. Feedback and contributions welcome!
