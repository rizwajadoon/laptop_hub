# 💻 Laptop Hub – Used Laptop Marketplace

🌐 **Live App:** https://laptop-766b8.web.app

Laptop Hub is a Flutter-based mobile application designed to make buying and selling used laptops easier. It provides users with a simple and user-friendly platform to explore available laptops, view product details, add their own listings, and manage their profiles.

## 🚀 Project Overview

Laptop Hub is developed as a Software Engineering academic project at COMSATS University Islamabad, Abbottabad Campus.

The application focuses on providing an easy-to-use interface for users who want to buy or sell second-hand laptops.

## ✨ Features

- 🔐 User Authentication (Login & Sign Up with Firebase Auth)
  - Strong password policy on sign-up: at least 8 characters with uppercase, lowercase, a number and a special character, with a live requirements checklist and strength meter
  - After registering, the user is signed out and must log in again (the app does not open directly)
  - Continue with Google and Forgot Password (password reset email)
  - Continue as Guest
- 🏠 Home Screen with Available Laptops (grid/list view)
- 🔍 Search, Categories, Sort (price/name) and Filters (price range, condition and city when sellers add it)
- 🔄 Pull-to-refresh on Home
- 🕘 Recently Viewed laptops strip on Home
- ❤️ Favourites (saved on the device, survive restarts)
- 💻 Laptop Details with seller contact (chat/call/WhatsApp when the seller adds a phone number), share and Report Listing
- 💬 In-app Chat between buyer and seller (Firestore), with a Chats list in Profile
- ⭐ Ratings & Reviews on every laptop (average stars + comments)
- ➕ Add New Laptop Listings (Sell) with photo, optional phone number and city
- 📋 My Listings (edit and delete your listings)
- 🛒 Order Confirmation with multiple payment options:
  - Cash on Delivery / Pay on Meetup
  - JazzCash and EasyPaisa (mobile account number validation)
  - Debit/Credit Card — **demo only, no real charge is made** (only the last 4 digits are stored)
  - Bank Transfer / IBAN
  - JazzCash, EasyPaisa and Bank payments are recorded as "Pending Verification" (no real payment gateway is integrated)
- 🧾 My Orders with status timeline (Placed → Confirmed → Shipped → Delivered) and Cancel Order before shipping
- 🔔 Notifications (order updates from Firestore)
- ❓ Help & FAQ, About and Terms & Privacy pages in Profile
- 👤 User Profile Management (edit name/details, profile picture)
- 🌙 Dark Mode toggle (saved on the device)
- ☁️ Firebase Integration (Auth + Cloud Firestore)

## 🛠️ Technologies Used

- **Flutter** – Mobile Application Development
- **Dart** – Programming Language
- **Firebase** – Backend Services
- **Cloud Firestore** – Database
- **Android Studio** – Development Environment
- **Git & GitHub** – Version Control

## 🎨 UI Design

The application uses a clean and modern interface with:

- Navy Blue – `#173B63`
- Teal – `#14B8A6`
- Light Background – `#F4F6FA`

## 📂 Project Structure

```text
laptop_hub/
│
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── models/
│   ├── screens/
│   └── widgets/
│
├── assets/
│   └── images/
│
├── android/
├── pubspec.yaml
└── README.md
```

*Note: The folder structure may vary according to the latest project implementation.*

## ⚙️ Installation & Setup

1. Clone the repository:

```bash
git clone https://github.com/rizwajadoon/laptop_hub.git
```

2. Open the project folder:

```bash
cd laptop_hub
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

**Note:** Firebase configuration is required to run the Firebase-enabled version of the application.

## 🎓 Academic Information

- **University:** COMSATS University Islamabad, Abbottabad Campus
- **Department:** Software Engineering
- **Semester:** 5th Semester
- **Section:** BSE-5C
- **Course:** Mobile Application Development
- **Project Name:** Laptop Hub

## 👩‍💻 Developer

**Rizwa Jadoon**

Software Engineering Student | Flutter Developer

GitHub: [@rizwajadoon](https://github.com/rizwajadoon)

---

⭐ If you find this project interesting, don't forget to star the repository!
