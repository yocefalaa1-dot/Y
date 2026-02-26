# 🤖 AutoFlow — تطبيق أتمتة ذكي

تطبيق أتمتة مستوحى من Tasker وMacroDroid بواجهة سهلة وجميلة.

---

## 🏗️ هيكل المشروع

```
automation_app/
├── lib/
│   ├── main.dart                    # نقطة البداية
│   ├── models/automation.dart       # نموذج البيانات
│   ├── screens/
│   │   ├── home_screen.dart         # الشاشة الرئيسية
│   │   └── add_automation_screen.dart # إضافة أتمتة
│   └── services/
│       └── automation_service.dart  # منطق الأتمتة
├── android/app/src/main/
│   ├── kotlin/com/automation/app/
│   │   ├── MainActivity.kt          # Platform Channel
│   │   ├── AutomationService.kt     # Foreground Service
│   │   └── TriggerReceiver.kt       # BroadcastReceiver
│   └── AndroidManifest.xml          # الصلاحيات
├── codemagic.yaml                   # البناء على Codemagic
└── .github/workflows/build.yml      # البناء على GitHub Actions
```

---

## 🚀 خطوات رفع المشروع وبناء APK

### الخطوة 1 — رفع على GitHub

```bash
# في Termux
cd ~
git clone https://github.com/YOUR_USERNAME/automation-app.git
cp -r automation_app/* automation-app/
cd automation-app
git add .
git commit -m "Initial AutoFlow project"
git push origin main
```

### الخطوة 2 — بناء APK على Codemagic (مجاني)

1. روح على **codemagic.io** وسجّل بحساب GitHub
2. اضغط **Add application** واختر الـ repo
3. اختر **Flutter** كـ framework
4. اضغط **Start build**
5. بعد 5-10 دقائق هتلاقي APK جاهز للتنزيل 🎉

### الخطوة 3 (بديل) — GitHub Actions

1. ادفع الكود على GitHub
2. روح على **Actions** tab في الـ repo
3. شغّل الـ workflow
4. حمّل الـ APK من **Artifacts**

---

## ✨ المميزات

### Triggers (المشغّلات)
- 🔌 جهاز يشحن
- 📶 WiFi اتوصل
- 🪫 بطارية منخفضة
- ⏰ وقت محدد
- 🔘 ضغطة زر

### Actions (الإجراءات)
- 🔔 إظهار إشعار
- ✅ تشغيل WiFi
- ❌ إيقاف WiFi
- 🔊 تشغيل صوت
- 📱 فتح تطبيق

---

## 🔧 إضافة Triggers وActions جديدة

### إضافة Trigger جديد
في `lib/models/automation.dart` أضف:
```dart
enum TriggerType {
  // ... الموجودين
  bluetoothConnected, // جديد
}
```

وفي `TriggerReceiver.kt`:
```kotlin
"android.bluetooth.adapter.action.STATE_CHANGED" -> "BLUETOOTH"
```

---

## 📦 المتطلبات
- Flutter 3.19+
- Android SDK 21+
- Kotlin 1.9+
