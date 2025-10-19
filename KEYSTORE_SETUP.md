# إعداد Keystore للتوقيع على التطبيق

## خطوات إنشاء Keystore

### 1. إنشاء Keystore جديد
افتح Terminal/CMD في مجلد المشروع وقم بتشغيل الأمر التالي:

```bash
keytool -genkey -v -keystore android/noteify-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias noteify-key
```

### 2. املأ المعلومات المطلوبة
سيطلب منك:
- كلمة مرور للـ keystore (احفظها!)
- كلمة مرور للـ key (يمكن أن تكون نفسها)
- الاسم الأول والأخير
- اسم الوحدة التنظيمية
- اسم المنظمة
- المدينة
- المحافظة/الولاية
- رمز البلد (مثل: SY, SA, AE)

### 3. إنشاء ملف key.properties
أنشئ ملف في `android/key.properties` وضع فيه:

```properties
storePassword=كلمة_المرور_للـstore
keyPassword=كلمة_المرور_للـkey
keyAlias=noteify-key
storeFile=noteify-keystore.jks
```

**⚠️ مهم جداً:**
- لا ترفع ملف `key.properties` أو `noteify-keystore.jks` على Git
- احفظ نسخة احتياطية منهم في مكان آمن
- بدونهم لن تستطيع تحديث التطبيق على Google Play

### 4. إضافة إلى .gitignore
تأكد من وجود هذه السطور في `.gitignore`:

```
android/key.properties
android/*.jks
android/*.keystore
```

### 5. بناء APK موقع للإصدار
```bash
flutter build apk --release
```

أو AAB (مفضل لـ Google Play):
```bash
flutter build appbundle --release
```

سيكون الملف في:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

## ملاحظات
- Google Play يتطلب AAB وليس APK
- احتفظ بنسخة من keystore في مكان آمن
- إذا فقدت keystore لن تستطيع تحديث التطبيق أبداً


