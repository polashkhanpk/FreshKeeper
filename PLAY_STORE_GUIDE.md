# 🚀 FreshKeeper - Google Play Store Publishing Guide

এই গাইডটিতে **FreshKeeper** অ্যাপটি গুগল প্লে স্টোরে সফলভাবে আপলোড এবং পাবলিশ করার সম্পূর্ণ ধাপগুলো সহজ বাংলায় বিস্তারিত বর্ণনা করা হলো।

---

## 📌 ধাপ ১: Google Play Developer Account তৈরি

1. [Google Play Console](https://play.google.com/console/signup) এ যান।
2. আপনার গুগল অ্যাকাউন্ট দিয়ে লগইন করুন এবং **\$25** ওয়ান-টাইম রেজিস্ট্রেশন ফি প্রদান করে ডেভেলপার একাউন্ট ভেরিফাই করুন।
3. অ্যাকাউন্ট খোলার পর **"Create app"** বাটনে ক্লিক করুন:
   - **App name:** `FreshKeeper - Food & Expiry Tracker`
   - **Default language:** English (United States)
   - **App or Game:** App
   - **Free or Paid:** Free

---

## 🔑 ধাপ ২: Release Signing Key (Keystore) তৈরি

প্লে স্টোরে আপলোড করার জন্য একটি সিকিউর সাইনিং কী প্রয়োজন।

### ১. টার্মিনালে নিচের কমান্ডটি চালান:
```bash
keytool -genkey -v -keystore android/app-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias freshkeeper_key
```
> ⚠️ **গুরুত্বপূর্ণ:** পাসওয়ার্ড এবং যে তথ্যগুলো চাইবে সেগুলো মনে রাখুন বা নোট করে রাখুন। `app-release-key.jks` ফাইলটি কোনোভাবেই হারানো বা পাবলিক গিটহাবে আপলোড করা যাবে না।

### ২. `key.properties` ফাইল তৈরি করুন:
`android/` ফোল্ডারের ভেতর `key.properties` নামে একটি ফাইল তৈরি করুন এবং আপনার পাসওয়ার্ড দিন:
```properties
storePassword=আপনার_পাসওয়ার্ড_এখানে
keyPassword=আপনার_পাসওয়ার্ড_এখানে
keyAlias=freshkeeper_key
storeFile=app-release-key.jks
```

---

## 📦 ধাপ ৩: Production App Bundle (.aab) তৈরি

টার্মিনালে নিচের কমান্ডটি দিন:
```bash
flutter build appbundle --release
```
বিল্ড সফল হলে ফাইলটি পাবেন:
`build/app/outputs/bundle/release/app-release.aab`
> 💡 প্লে স্টোরে সরাসরি `.aab` ফাইল আপলোড করতে হয় (APK নয়)।

---

## 📋 ধাপ ৪: Google Play Console ফর্ম ও পলিসি সেটিংস

### ১. App Access:
- **"All functionality is available without special access"** সিলেক্ট করুন (যেহেতু অ্যাপে কোনো লগইন/সাইনআপ নেই)।

### ২. Ads:
- **"No, my app does not contain ads"** নির্বাচন করুন।

### ৩. Content Rating (বয়স নির্ধারণ):
- প্রশ্নাবলীতে Utility / Food Tracker হিসেবে উত্তর দিন (সব উত্তর No/None হবে)। এতে অ্যাপটি **Everyone (3+)** রেটিং পাবে।

### 4. Target Audience:
- Target age: **18 and above** (বা 13+)।

### 5. Data Safety Form (ডাটা প্রাইভেসি):
- **Does your app collect or share any user data?** -> নির্বাচন করুন: **No**
- কারণ: FreshKeeper সম্পূর্ণ অফলাইনে ডিভাইসের লোকাল স্টোরেজে ডাটা রাখে, কোনো রিমোট সার্ভারে ডাটা পাঠায় না।

### 6. Privacy Policy URL:
- প্লে স্টোরে একটি প্রাইভেসি পলিসি লিংক দিতে হয়। যেহেতু অ্যাপটি ১০০% অফলাইন, আপনি নিচের পলিসিটি একটি ফ্রি GitHub Gist বা Notion পেজে পেস্ট করে সেই লিংকটি দিতে পারেন:

> **Privacy Policy Summary:**
> *"FreshKeeper is built as an offline-first utility. FreshKeeper does not collect, track, or share any personal information, inventory items, or device data with third parties. All data is saved exclusively on the user's local device."*

---

## 🎨 ধাপ ৫: Store Listing (স্টোর লিস্টিং কনটেন্ট)

### 🏷️ App Title (৩০ অক্ষরের মধ্যে):
`FreshKeeper - Food Tracker`

### 📝 Short Description (৮০ অক্ষরের মধ্যে):
`Track food expiry dates, reduce kitchen waste, and get smart recipe ideas.`

### 📄 Full Description:
```markdown
Keep your kitchen organized and stop wasting food with FreshKeeper!

FreshKeeper is your 100% offline, privacy-first kitchen pantry and fridge manager. Track expiration dates, get smart recipe suggestions based on ingredients you already have, and save money every month.

✨ Key Features:
• 🧊 Multi-Location Storage: Organize items in your Fridge, Freezer, or Pantry.
• ⏳ Expiry Alerts: Get gentle daily reminders before your food expires.
• 🍳 Smart Recipe Matcher: Browse 20+ built-in recipes or create your own custom dishes matched to your active ingredients.
• ⚡ Smart Shelf-Life Defaults: Fast logging with auto-calculated expiry dates.
• 🔒 100% Offline & Private: No account or internet required. Your kitchen data stays strictly on your device.
• 📋 Easy Backup & Restore: Export and import your inventory anytime with JSON backup.

Download FreshKeeper today and start reducing food waste!
```

---

## 🚀 ধাপ ৬: Review & Release

1. Play Console-এর **Production** (বা **Closed Testing**) সেকশনে যান।
2. **"Create new release"** চাপুন এবং `app-release.aab` ফাইলটি ড্র্যাগ অ্যান্ড ড্রপ করে আপলোড করুন।
3. **"Save"** এবং **"Review release"** এ ক্লিক করে সাবমিট করুন।
4. গুগল টিম ৩-৫ দিনের মধ্যে রিভিউ করে অ্যাপটি প্লে স্টোরে লাইভ করে দেবে! 🎉
