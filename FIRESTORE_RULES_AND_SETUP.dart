// ═══════════════════════════════════════════════════════════════════
// FIRESTORE SECURITY RULES  →  paste into Firebase Console
// ═══════════════════════════════════════════════════════════════════
//
// rules_version = '2';
// service cloud.firestore {
//   match /databases/{database}/documents {
//
//     // ── Helper functions ────────────────────────────────────────
//     function isSignedIn() {
//       return request.auth != null;
//     }
//
//     function isOwner(userId) {
//       return request.auth.uid == userId;
//     }
//
//     function isAdmin() {
//       return isSignedIn() &&
//         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
//     }
//
//     // ── users ────────────────────────────────────────────────────
//     match /users/{userId} {
//       allow read: if isSignedIn() && (isOwner(userId) || isAdmin());
//       allow create: if isSignedIn() && isOwner(userId);
//       allow update: if isSignedIn() && (isOwner(userId) || isAdmin());
//       allow delete: if isAdmin();
//
//       // wishlist subcollection
//       match /wishlist/{productId} {
//         allow read, write: if isSignedIn() && isOwner(userId);
//       }
//     }
//
//     // ── products ─────────────────────────────────────────────────
//     match /products/{productId} {
//       allow read: if true;             // anyone can browse
//       allow create, update, delete: if isAdmin();
//     }
//
//     // ── orders ───────────────────────────────────────────────────
//     match /orders/{orderId} {
//       allow read: if isSignedIn() &&
//         (resource.data.userId == request.auth.uid || isAdmin());
//       allow create: if isSignedIn();
//       allow update: if isAdmin();
//       allow delete: if isAdmin();
//     }
//   }
// }
//
// ═══════════════════════════════════════════════════════════════════
// FIRESTORE INDEXES  (auto-created when you run queries, or add manually)
// ═══════════════════════════════════════════════════════════════════
//
// Collection: orders
//   Fields: userId ASC, createdAt DESC
//   Fields: status ASC, createdAt DESC
//
// Collection: products
//   Fields: category ASC, createdAt DESC
//
// ═══════════════════════════════════════════════════════════════════
// HOW TO MAKE YOUR ACCOUNT AN ADMIN
// ═══════════════════════════════════════════════════════════════════
//
// 1. Sign up in the app normally with your admin email
// 2. Go to Firebase Console → Firestore → users collection
// 3. Find your document (it will have your UID)
// 4. Edit the 'role' field from "user" to "admin"
// 5. Next time you sign in, the app will route you to Admin Panel
//
// ═══════════════════════════════════════════════════════════════════
// CLOUDINARY SETUP
// ═══════════════════════════════════════════════════════════════════
//
// 1. Log in to https://console.cloudinary.com (cloud: dv0xtkava)
// 2. Go to Settings → Upload → Upload Presets
// 3. Click "Add upload preset"
//    - Preset name: ecommerce_unsigned
//    - Signing mode: Unsigned
//    - Folder: ecommerce_products   (for product images)
// 4. Save
// 5. Create another preset for avatars:
//    - Preset name: ecommerce_unsigned  (same preset, folder is passed dynamically)
//
// ═══════════════════════════════════════════════════════════════════
